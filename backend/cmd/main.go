package main

import (
	"backend/server"
	"log"
	"os"

	"github.com/joho/godotenv"
)

func main() {
	// Загружаем переменные окружения из .env
	// Ищем .env рядом с бинарником и на уровень выше
	envPath := ".env"
	if _, err := os.Stat(envPath); os.IsNotExist(err) {
		envPath = "../.env"
	}
	if err := godotenv.Load(envPath); err != nil {
		log.Printf("Warning: .env file not found or could not be loaded: %v", err)
	}

	r := server.SetupRouter()
	port := "8081"
	log.Printf("Starting server on :%s", port)
	log.Fatal(r.Run(":" + port))
}
