package routes

import (
	"github.com/gorilla/mux"
	"task-attendance-backend/controllers"
)

func AttendanceRoutes(router *mux.Router) {
	router.HandleFunc("/attendance/check-in", controllers.CheckIn).Methods("POST")
	router.HandleFunc("/attendance/check-out", controllers.CheckOut).Methods("POST")
	router.HandleFunc("/attendance/today", controllers.TodayAttendance).Methods("POST")
	router.HandleFunc("/attendance/history", controllers.AttendanceHistory).Methods("POST")
}