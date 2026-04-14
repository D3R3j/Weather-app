package server

import (
	"github.com/gin-gonic/gin"
)

// SetupRouter настраивает маршруты сервера
func SetupRouter() *gin.Engine {
	gin.SetMode(gin.ReleaseMode)
	r := gin.New()
	r.Use(gin.Recovery())
	r.GET("/weather", GetWeather)
	return r
}
