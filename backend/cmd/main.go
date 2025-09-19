package main

import (
	"backend/server"
	"log"

	"github.com/joho/godotenv"
)

func main() {
	// Загружаем переменные окружения из .env
	if err := godotenv.Load(); err != nil {
		log.Printf("Warning: .env file not found or could not be loaded: %v", err)
	}

	r := server.SetupRouter()
	port := "8081"
	log.Printf("Starting server on :%s", port)
	log.Fatal(r.Run(":" + port))
}
