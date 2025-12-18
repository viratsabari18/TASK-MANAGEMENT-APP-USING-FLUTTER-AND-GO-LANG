package routes

import (
	"github.com/gorilla/mux"
	"task-attendance-backend/controllers"
)

func AuthRoutes(router *mux.Router) {
	router.HandleFunc("/register", controllers.Register).Methods("POST")
	router.HandleFunc("/login", controllers.Login).Methods("POST")
	router.HandleFunc("/users", controllers.GetAllUsers).Methods("GET")
}