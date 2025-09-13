package main

import (
	"backend/server"
	"log"

	"github.com/joho/godotenv"
)

func main() {
	if err := godotenv.Load(); err != nil {
		log.Fatalf("Error loading .env file: %v", err) // Добавлено детальное сообщение об ошибке
	}
	r := server.SetupRouter()
	log.Fatal(r.Run(":8081"))
}
