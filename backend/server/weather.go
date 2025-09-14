package server

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"strings"

	"github.com/gin-gonic/gin"
)

// mapOpenWeatherToOpenMeteo преобразует описание OpenWeather в код Open-Meteo
func mapOpenWeatherToOpenMeteo(desc string) int {
	desc = strings.ToLower(desc)
	switch {
	case desc == "clear sky":
		return 0
	case desc == "mainly clear":
		return 1
	case desc == "partly cloudy":
		return 2
	case desc == "overcast clouds":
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
		return 0 // неизвестная погода -> ясное небо
	}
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

	url := fmt.Sprintf("https://api.openweathermap.org/data/2.5/weather?q=%s&appid=%s&units=metric", city, apiKey)
	resp, err := http.Get(url)
	if err != nil {
		log.Printf("Error fetching weather: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch weather data"})
		return
	}
	defer resp.Body.Close()

	var data map[string]interface{}
	if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
		log.Printf("Error decoding response: %v", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse response"})
		return
	}

	if cod, ok := data["cod"].(float64); ok && cod != 200 {
		msg, _ := data["message"].(string)
		c.JSON(http.StatusInternalServerError, gin.H{"error": msg})
		return
	}

	mainData, ok := data["main"].(map[string]interface{})
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "invalid main data"})
		return
	}

	weatherArray, ok := data["weather"].([]interface{})
	if !ok || len(weatherArray) == 0 {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "invalid weather data"})
		return
	}

	weatherItem, ok := weatherArray[0].(map[string]interface{})
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "invalid weather item"})
		return
	}

	temp, _ := mainData["temp"].(float64)
	humidity, _ := mainData["humidity"].(float64)
	pressureVal, _ := mainData["pressure"].(float64)

	description, _ := weatherItem["description"].(string)
	code := mapOpenWeatherToOpenMeteo(description)

	// Ветер
	windSpeed := 0.0
	if windData, ok := data["wind"].(map[string]interface{}); ok {
		windSpeed, _ = windData["speed"].(float64)
	}

	// Облачность
	clouds := 0.0
	if cloudsData, ok := data["clouds"].(map[string]interface{}); ok {
		clouds, _ = cloudsData["all"].(float64)
	}

	c.JSON(http.StatusOK, gin.H{
		"temp":        temp,
		"humidity":    humidity,
		"description": fmt.Sprintf("%d", code),
		"extra": map[string]interface{}{
			"wind_speed": windSpeed,
			"pressure":   pressureVal,
			"clouds":     clouds,
		},
	})

}
