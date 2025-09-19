package server

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"net/url"
	"os"
	"strings"

	"github.com/gin-gonic/gin"
)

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

	cityEncoded := url.QueryEscape(city)
	forecastURL := fmt.Sprintf(
		"http://api.openweathermap.org/data/2.5/forecast?q=%s&units=metric&lang=en&appid=%s",
		cityEncoded, apiKey,
	)
	log.Printf("Forecast URL: %s", forecastURL)

	resp, err := http.Get(forecastURL)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to fetch forecast data"})
		return
	}
	defer resp.Body.Close()

	if resp.StatusCode != 200 {
		var errResp map[string]interface{}
		_ = json.NewDecoder(resp.Body).Decode(&errResp)
		c.JSON(resp.StatusCode, gin.H{"error": errResp})
		return
	}

	var data map[string]interface{}
	if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to parse forecast response"})
		return
	}

	list, ok := data["list"].([]interface{})
	if !ok || len(list) == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "no forecast data"})
		return
	}

	currentRaw := list[0].(map[string]interface{})
	mainData := currentRaw["main"].(map[string]interface{})
	weatherArr := currentRaw["weather"].([]interface{})
	weatherItem := weatherArr[0].(map[string]interface{})
	wind := currentRaw["wind"].(map[string]interface{})
	cloudsF := currentRaw["clouds"].(map[string]interface{})

	temp := mainData["temp"].(float64)
	humidity := int(mainData["humidity"].(float64))
	pressure := int(mainData["pressure"].(float64))
	description := weatherItem["description"].(string)
	code := mapOpenWeatherToOpenMeteo(description)
	windSpeed := wind["speed"].(float64)
	clouds := int(cloudsF["all"].(float64))

	// Прогноз на 7 дней (берем каждый 8-й элемент, OpenWeather возвращает каждые 3 часа)
	forecast := []map[string]interface{}{}
	for i := 0; i < len(list) && len(forecast) < 7; i += 8 {
		item := list[i].(map[string]interface{})
		main := item["main"].(map[string]interface{})
		weather := item["weather"].([]interface{})[0].(map[string]interface{})
		date := int64(item["dt"].(float64))

		forecast = append(forecast, map[string]interface{}{
			"date":         date,
			"temp":         main["temp"].(float64),
			"description":  weather["description"].(string),
			"weather_code": mapOpenWeatherToOpenMeteo(weather["description"].(string)),
		})
	}

	c.JSON(http.StatusOK, gin.H{
		"temp":         temp,
		"description":  description,
		"weather_code": code,
		"extra": map[string]interface{}{
			"wind_speed": windSpeed,
			"pressure":   pressure,
			"clouds":     clouds,
			"humidity":   humidity,
		},
		"forecast": forecast,
	})
}
