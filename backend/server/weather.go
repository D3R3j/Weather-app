package server

import (
	"encoding/json"
	"io/ioutil"
	"log"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
)

type OpenWeatherResponse struct {
	Cod     int    `json:"cod"`
	Message string `json:"message"`
}

func GetWeather(c *gin.Context) {
	city := c.Query("city")
	if city == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "city parameter is required"})
		return
	}

	apiKey := os.Getenv("OPENWEATHER_API_KEY")
	if apiKey == "" {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "API key not set"})
		return
	}

	url := "https://api.openweathermap.org/data/2.5/weather?q=" + city + "&appid=" + apiKey + "&units=metric"
	resp, err := http.Get(url)
	if err != nil {
		log.Printf("Error fetching weather: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch weather data"})
		return
	}
	defer resp.Body.Close()

	body, err := ioutil.ReadAll(resp.Body)
	if err != nil {
		log.Printf("Error reading response: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to read response"})
		return
	}

	var openWeatherResp OpenWeatherResponse
	if err := json.Unmarshal(body, &openWeatherResp); err != nil {
		log.Printf("Error unmarshalling response: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse response"})
		return
	}

	// Обрабатываем разные типы ошибок OpenWeatherMap
	if openWeatherResp.Cod != 200 {
		switch openWeatherResp.Cod {
		case 401:
			// Неправильный API ключ
			c.JSON(http.StatusUnauthorized, gin.H{"error": openWeatherResp.Message})
		case 404:
			// Город не найден
			c.JSON(http.StatusNotFound, gin.H{"error": openWeatherResp.Message})
		case 429:
			// Слишком много запросов
			c.JSON(http.StatusTooManyRequests, gin.H{"error": openWeatherResp.Message})
		default:
			// Другие ошибки
			c.JSON(http.StatusInternalServerError, gin.H{"error": openWeatherResp.Message})
		}
		return
	}

	// Если все хорошо, парсим данные погоды
	var weatherData struct {
		Main struct {
			Temp     float64 `json:"temp"`
			Humidity float64 `json:"humidity"`
		} `json:"main"`
		Weather []struct {
			Description string `json:"description"`
		} `json:"weather"`
	}
	if err := json.Unmarshal(body, &weatherData); err != nil {
		log.Printf("Error unmarshalling weather data: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse weather data"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"temp":        weatherData.Main.Temp,
		"humidity":    weatherData.Main.Humidity,
		"description": weatherData.Weather[0].Description,
	})
}
