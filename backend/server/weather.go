// Обработчик GetWeather — проксирует запрос к OpenWeather API, преобразует
// ответ в унифицированный формат (WMO weather codes, совместимые с Open-Meteo)
// и возвращает клиенту JSON.
//
// Архитектурное решение: приложение работает только с OpenWeather API, но
// транслирует его данные в формат, совместимый с Open-Meteo WMO codes.
// Это позволяет в будущем заменить источник данных без изменений на фронтенде.
package server

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
)

// httpClient — переиспользуемый HTTP-клиент с таймаутом 10 секунд.
//
// Почему переменная уровня пакета, а не создаётся в каждом запросе:
//   - http.Client кэширует TCP-соединения (keep-alive), что значительно
//     снижает задержку при повторных запросах к одному хосту.
//   - Таймаут на уровне клиента — дополнительная защита от зависания,
//     даже если context-таймаут по какой-то причине не сработает.
var httpClient = &http.Client{Timeout: 10 * time.Second}

// mapOpenWeatherToOpenMeteo преобразует текстовое описание погоды из OpenWeather
// (например, "clear sky", "light rain") в числовой WMO weather code,
// используемый Open-Meteo API.
//
// Это ключевая функция абстракции: фронтенд опирается на WMO-коды, а не
// на строки описания. Благодаря этому можно заменить OpenWeather на любой
// другой источник — достаточно переписать эту функцию.
//
// Сопоставление не является строгим 1-в-1 (OpenWeather и Open-Meteo используют
// разные классификации), поэтому функция выполняет приближённый маппинг
// по ключевым словам в описании.
func mapOpenWeatherToOpenMeteo(desc string) int {
	desc = strings.ToLower(desc)
	switch {
	case strings.Contains(desc, "clear sky"):
		return 0
	case strings.Contains(desc, "mainly clear"):
		return 1
	case strings.Contains(desc, "partly cloudy"):
		return 2
	case strings.Contains(desc, "overcast clouds"):
		return 3
	case strings.Contains(desc, "fog") || strings.Contains(desc, "mist"):
		return 45
	case strings.Contains(desc, "drizzle") && strings.Contains(desc, "light"):
		return 51
	case strings.Contains(desc, "drizzle") && strings.Contains(desc, "moderate"):
		return 53
	case strings.Contains(desc, "drizzle") && strings.Contains(desc, "heavy"):
		return 55
	case strings.Contains(desc, "rain") && strings.Contains(desc, "light"):
		return 61
	case strings.Contains(desc, "rain") && strings.Contains(desc, "moderate"):
		return 63
	case strings.Contains(desc, "rain") && strings.Contains(desc, "heavy"):
		return 65
	case strings.Contains(desc, "snow") && strings.Contains(desc, "light"):
		return 71
	case strings.Contains(desc, "snow") && strings.Contains(desc, "moderate"):
		return 73
	case strings.Contains(desc, "snow") && strings.Contains(desc, "heavy"):
		return 75
	case strings.Contains(desc, "thunderstorm") && strings.Contains(desc, "hail"):
		return 99
	case strings.Contains(desc, "thunderstorm"):
		return 95
	default:
		return 0
	}
}

// Typed structs для OpenWeather API response.
//
// Почему typed structs, а не map[string]interface{}:
//   1. Безопасность типов — компилятор проверяет, что поля существуют и имеют
//      правильный тип. Ошибка в имени JSON-тега ловится на этапе компиляции
//      (при использовании vet/linter) или при декодировании, а не во время
//      выполнения при случайном обращении к несуществующему ключу.
//   2. Производительность — json.Decoder заполняет структуру напрямую,
//      без промежуточных аллокаций map и интерфейсных значений.
//   3. Самодокументируемость — по структуре видно, какие именно поля из ответа
//      API нам нужны, что упрощает поддержку и рефакторинг.
//   4. Вложенные структуры отражают иерархию JSON-ответа OpenWeather,
//      что делает код более читаемым.
//
// Префикс "ow" (openweather) отличает эти типы от потенциальных будущих
// структур для других API. Теги json:"" указывают Decoder'у, в какие поля
// записывать данные из JSON-ключей.

type owMain struct {
	Temp     float64 `json:"temp"`
	FeelsLike float64 `json:"feels_like"`
	Humidity float64 `json:"humidity"`
	Pressure float64 `json:"pressure"`
}

type owWeather struct {
	Description string `json:"description"`
}

type owWind struct {
	Speed float64 `json:"speed"`
	Gust  float64 `json:"gust"`
}

type owClouds struct {
	All float64 `json:"all"`
}

type owSys struct {
	Pod string `json:"pod"`
}

type owListItem struct {
	Dt         float64     `json:"dt"`
	DtTxt      string      `json:"dt_txt"`
	Main       owMain      `json:"main"`
	Weather    []owWeather `json:"weather"`
	Wind       owWind      `json:"wind"`
	Clouds     owClouds    `json:"clouds"`
	Visibility float64     `json:"visibility"`
	Pop        float64     `json:"pop"`
	Sys        owSys       `json:"sys"`
}

type owResponse struct {
	List []owListItem `json:"list"`
	Cod  string       `json:"cod"`
	Msg  float64      `json:"message"`
}

// GetWeather — обработчик GET /weather?city=<название>.
//
// Поток выполнения:
//   1. Валидация входных параметров (наличие и безопасность city).
//   2. Проверка API-ключа в окружении.
//   3. Формирование и выполнение запроса к OpenWeather Forecast API.
//   4. Парсинг ответа в типизированные структуры.
//   5. Преобразование данных в единый формат (WMO codes) и ответ клиенту.
//
// Безопасность:
//   - Контекст запроса связан с c.Request.Context() — если клиент
//     отключится до завершения, запрос к OpenWeather будет автоматически
//     отменён, что экономит ресурсы сервера.
//   - Детали ошибок upstream-сервера не передаются клиенту (это предотвращает
//     утечку внутренней информации, например, IP-адресов или деталей инфраструктуры).
func GetWeather(c *gin.Context) {
	city := c.Query("city")
	if city == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "city parameter is required"})
		return
	}

	// Валидация: ограничение длины и запрет спецсимволов.
	// Лимит в 100 символов предотвращает потенциальные атаки с аномально
	// длинными строками, которые могут вызвать проблемы в URL или при
	// передаче в upstream API.
	// Примечание: url.QueryEscape ниже дополнительно экранирует спецсимволы,
	// поэтому явная проверка на символы не требуется.
	if len(city) > 100 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "city name is too long (max 100 characters)"})
		return
	}

	apiKey := os.Getenv("OPENWEATHER_API_KEY")
	if apiKey == "" {
		// 500 — это ошибка сервера, а не клиента: API-ключ должен быть
		// настроен администратором, клиент не может это исправить.
		c.JSON(http.StatusInternalServerError, gin.H{"error": "API key not set"})
		return
	}

	// url.QueryEscape гарантирует, что название города безопасно
	// встроено в URL — все спецсимволы (пробелы, кириллица и т.д.)
	// будут корректно закодированы.
	cityEncoded := url.QueryEscape(city)
	forecastURL := fmt.Sprintf(
		"http://api.openweathermap.org/data/2.5/forecast?q=%s&units=metric&lang=en&appid=%s",
		cityEncoded, apiKey,
	)

	// Используем context запроса для отмены при отключении клиента.
	// c.Request.Context() отменяется автоматически, если клиент разрывает соединение.
	// WithTimeout добавляет дополнительный дедлайн (10 с) — страховка от
	// медленно отвечающего upstream API.
	ctx, cancel := context.WithTimeout(c.Request.Context(), 10*time.Second)
	defer cancel()

	// http.NewRequestWithContext привязывает запрос к контексту.
	// Если контекст будет отменён (клиент отключился или истёк таймаут),
	// запрос будет прерван — даже если тело ответа ещё не прочитано.
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, forecastURL, nil)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create request"})
		return
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		// Различаем таймаут и другие ошибки сети.
		// 504 Gateway Timeout сообщает клиенту, что проблема во времени ожидания,
		// а не в полной недоступности сервиса.
		if ctx.Err() == context.DeadlineExceeded {
			c.JSON(http.StatusGatewayTimeout, gin.H{"error": "upstream request timed out"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch forecast data"})
		return
	}
	defer resp.Body.Close()

	// Не передаём детали upstream ошибки клиенту — это мера безопасности.
	// Ответ upstream может содержать внутреннюю информацию (IP, версию ПО,
	// детали инфраструктуры), которая не должна быть видна внешним клиентам.
	// 502 Bad Gateway — стандартный код для ошибок прокси-сервера.
	if resp.StatusCode != http.StatusOK {
		c.JSON(http.StatusBadGateway, gin.H{"error": "weather service returned an error"})
		return
	}

	// json.NewDecoder(resp.Body).Decode читает и парсит JSON потоково,
	// без загрузки всего тела в память (в отличие от io.ReadAll + json.Unmarshal).
	// Для ответов OpenWeather это не критично (тело небольшое), но является
	// хорошей практикой для обработки HTTP-ответов.
	var data owResponse
	if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse forecast response"})
		return
	}

	// Проверка на пустой массив — OpenWeather возвращает {"cod":"404"} для
	// несуществующих городов, при этом List будет пустым.
	if len(data.List) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "no forecast data"})
		return
	}

	current := data.List[0]
	// Защита от nil-паники: если массив Weather пуст, доступ по индексу [0]
	// вызовет панику, которую Recovery поймает, но лучше предотвратить явно.
	if len(current.Weather) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "no weather description in current data"})
		return
	}

	description := current.Weather[0].Description
	code := mapOpenWeatherToOpenMeteo(description)

	// Прогноз на 5 дней (берём каждый 8-й элемент, OpenWeather возвращает данные каждые 3 часа).
	// OpenWeather Forecast API отдаёт 40 записей (3h * 40 = 5 дней).
	// Шаг 8 соответствует 24 часам (8 * 3h = 24h), то есть по одной записи на день.
	forecast := []map[string]interface{}{}
	for i := 0; i < len(data.List) && len(forecast) < 5; i += 8 {
		item := data.List[i]
		if len(item.Weather) == 0 {
			continue
		}
		// Здесь используется map[string]interface{}, а не typed struct,
		// потому что это формат ответа для фронтенда, а не парсинг внешнего API.
		// gin.H — это alias для map[string]interface{}, который gin.H
		// автоматически сериализует в JSON. Создание отдельной структуры
		// для ответа избыточно — формат прост и стабилен.
		forecast = append(forecast, map[string]interface{}{
			"date":         int64(item.Dt),
			"temp":         item.Main.Temp,
			"description":  item.Weather[0].Description,
			"weather_code": mapOpenWeatherToOpenMeteo(item.Weather[0].Description),
		})
	}

	// Формируем финальный ответ. Структура:
	//   - temp, description, weather_code — текущая погода.
	//   - extra — дополнительные метрики (ветер, давление, облачность, влажность,
	//             ощущается как, порывы ветра, видимость, вероятность осадков, период).
	//   - forecast — массив из 5 дневных прогнозов.
	//
	// Давление и влажность приводятся к int, потому что OpenWeather
	// возвращает их как float64, но дробная часть не несёт смысла
	// (значения всегда целочисленные в ответе API).
	// Visibility переводим из метров в километры.
	c.JSON(http.StatusOK, gin.H{
		"temp":         current.Main.Temp,
		"description":  description,
		"weather_code": code,
		"extra": map[string]interface{}{
			"wind_speed":  current.Wind.Speed,
			"wind_gust":   current.Wind.Gust,
			"pressure":    int(current.Main.Pressure),
			"clouds":      int(current.Clouds.All),
			"humidity":    int(current.Main.Humidity),
			"feels_like":  current.Main.FeelsLike,
			"visibility":  current.Visibility / 1000.0,
			"pop":         current.Pop * 100,
			"period":      current.Sys.Pod,
		},
		"forecast": forecast,
	})
}

// SuggestCities — обработчик GET /suggest?q=<запрос>.
//
// Использует OpenWeather Geocoding API для поиска городов по частичному
// совпадению названия. Возвращает до 5 вариантов с именем и страной.
//
// Пример ответа:
//
//	[
//	  {"name": "Moscow", "country": "RU", "lat": 55.75, "lon": 37.62},
//	  {"name": "Moscow", "country": "US", "lat": 39.38, "lon": -74.52}
//	]
func SuggestCities(c *gin.Context) {
	query := c.Query("q")
	if query == "" || len(query) < 2 {
		// Минимум 2 символа — меньше слишком размытый запрос,
		// Geocoding API вернёт слишком много результатов.
		c.JSON(http.StatusOK, []interface{}{})
		return
	}

	apiKey := os.Getenv("OPENWEATHER_API_KEY")
	if apiKey == "" {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "API key not set"})
		return
	}

	// limit=5 — достаточно для подсказок, не перегружаем ответ.
	geoURL := fmt.Sprintf(
		"http://api.openweathermap.org/geo/1.0/direct?q=%s&limit=5&appid=%s",
		url.QueryEscape(query), apiKey,
	)

	ctx, cancel := context.WithTimeout(c.Request.Context(), 5*time.Second)
	defer cancel()

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, geoURL, nil)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create request"})
		return
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch city suggestions"})
		return
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		c.JSON(http.StatusOK, []interface{}{})
		return
	}

	// Парсим ответ Geocoding API в простой формат для фронтенда.
	var results []map[string]interface{}
	if err := json.NewDecoder(resp.Body).Decode(&results); err != nil {
		c.JSON(http.StatusOK, []interface{}{})
		return
	}

	// Возвращаем только нужные поля: имя, страна, координаты.
	suggestions := make([]map[string]interface{}, 0, len(results))
	for _, r := range results {
		suggestions = append(suggestions, map[string]interface{}{
			"name":    r["name"],
			"country": r["country"],
			"state":   r["state"],
			"lat":     r["lat"],
			"lon":     r["lon"],
		})
	}

	c.JSON(http.StatusOK, suggestions)
}
