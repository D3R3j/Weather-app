package server

import "github.com/gin-gonic/gin"

// SetupRouter настраивает маршруты сервера
func SetupRouter() *gin.Engine {
	r := gin.Default()
	r.GET("/weather", GetWeather)
	return r
}
