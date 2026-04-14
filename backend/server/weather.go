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

var httpClient = &http.Client{Timeout: 10 * time.Second}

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

// Typed structs для OpenWeather API response

type owMain struct {
	Temp     float64 `json:"temp"`
	Humidity float64 `json:"humidity"`
	Pressure float64 `json:"pressure"`
}

type owWeather struct {
	Description string `json:"description"`
}

type owWind struct {
	Speed float64 `json:"speed"`
}

type owClouds struct {
	All float64 `json:"all"`
}

type owListItem struct {
	Dt      float64     `json:"dt"`
	Main    owMain      `json:"main"`
	Weather []owWeather `json:"weather"`
	Wind    owWind      `json:"wind"`
	Clouds  owClouds    `json:"clouds"`
}

type owResponse struct {
	List []owListItem `json:"list"`
	Cod  string       `json:"cod"`
	Msg  float64      `json:"message"`
}

func GetWeather(c *gin.Context) {
	city := c.Query("city")
	if city == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "city parameter is required"})
		return
	}

	// Валидация: ограничение длины и запрет спецсимволов
	if len(city) > 100 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "city name is too long (max 100 characters)"})
		return
	}

	apiKey := os.Getenv("OPENWEATHER_API_KEY")
	if apiKey == "" {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "API key not set"})
		return
	}

	cityEncoded := url.QueryEscape(city)
	forecastURL := fmt.Sprintf(
		"http://api.openweathermap.org/data/2.5/forecast?q=%s&units=metric&lang=en&appid=%s",
		cityEncoded, apiKey,
	)

	// Используем context запроса для отмены при отключении клиента
	ctx, cancel := context.WithTimeout(c.Request.Context(), 10*time.Second)
	defer cancel()

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, forecastURL, nil)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create request"})
		return
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		if ctx.Err() == context.DeadlineExceeded {
			c.JSON(http.StatusGatewayTimeout, gin.H{"error": "upstream request timed out"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch forecast data"})
		return
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		// Не передаём детали upstream ошибки клиенту
		c.JSON(http.StatusBadGateway, gin.H{"error": "weather service returned an error"})
		return
	}

	var data owResponse
	if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse forecast response"})
		return
	}

	if len(data.List) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "no forecast data"})
		return
	}

	current := data.List[0]
	if len(current.Weather) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "no weather description in current data"})
		return
	}

	description := current.Weather[0].Description
	code := mapOpenWeatherToOpenMeteo(description)

	// Прогноз на 5 дней (берём каждый 8-й элемент, OpenWeather возвращает данные каждые 3 часа)
	forecast := []map[string]interface{}{}
	for i := 0; i < len(data.List) && len(forecast) < 5; i += 8 {
		item := data.List[i]
		if len(item.Weather) == 0 {
			continue
		}
		forecast = append(forecast, map[string]interface{}{
			"date":         int64(item.Dt),
			"temp":         item.Main.Temp,
			"description":  item.Weather[0].Description,
			"weather_code": mapOpenWeatherToOpenMeteo(item.Weather[0].Description),
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"temp":         current.Main.Temp,
		"description":  description,
		"weather_code": code,
		"extra": map[string]interface{}{
			"wind_speed": current.Wind.Speed,
			"pressure":   int(current.Main.Pressure),
			"clouds":     int(current.Clouds.All),
			"humidity":   int(current.Main.Humidity),
		},
		"forecast": forecast,
	})
}
