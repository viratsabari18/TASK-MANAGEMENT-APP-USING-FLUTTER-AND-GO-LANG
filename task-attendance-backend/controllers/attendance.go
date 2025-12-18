package controllers

import (
	"encoding/json"
	"fmt"
	"net/http"
	"time"

	"task-attendance-backend/config"
	"task-attendance-backend/models"
)

type AttendanceRequest struct {
	UserID string `json:"user_id"`
}

func CheckIn(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	
	var req AttendanceRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Invalid request body",
		})
		return
	}

	if req.UserID == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "User ID is required",
		})
		return
	}

	today := time.Now().Truncate(24 * time.Hour)

	// Check if already checked in today
	var existing models.Attendance
	if err := config.DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&existing).Error; err == nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Already checked in today",
		})
		return
	}

	// Create attendance record
	attendance := models.Attendance{
		UserID:  req.UserID,
		CheckIn: time.Now(),
		Date:    today,
	}

	if err := config.DB.Create(&attendance).Error; err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Failed to check in",
		})
		return
	}

	json.NewEncoder(w).Encode(map[string]interface{}{
		"success": true,
		"message": "Checked in successfully",
		"data":    attendance,
	})
}

func CheckOut(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	
	var req AttendanceRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Invalid request body",
		})
		return
	}

	if req.UserID == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "User ID is required",
		})
		return
	}

	today := time.Now().Truncate(24 * time.Hour)

	// Find today's attendance
	var attendance models.Attendance
	if err := config.DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&attendance).Error; err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Check-in not found for today",
		})
		return
	}

	// Check if already checked out
	if attendance.CheckOut != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Already checked out today",
		})
		return
	}

	// Calculate working hours
	checkOutTime := time.Now()
	duration := checkOutTime.Sub(attendance.CheckIn)
	hours := int(duration.Hours())
	minutes := int(duration.Minutes()) % 60
	workingHours := formatDuration(hours, minutes)

	// Update attendance
	attendance.CheckOut = &checkOutTime
	attendance.WorkingHours = &workingHours

	if err := config.DB.Save(&attendance).Error; err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Failed to check out",
		})
		return
	}

	json.NewEncoder(w).Encode(map[string]interface{}{
		"success":       true,
		"message":       "Checked out successfully",
		"working_hours": workingHours,
		"data":          attendance,
	})
}

func TodayAttendance(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	
	var req AttendanceRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Invalid request body",
		})
		return
	}

	if req.UserID == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "User ID is required",
		})
		return
	}

	today := time.Now().Truncate(24 * time.Hour)

	var attendance models.Attendance
	if err := config.DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&attendance).Error; err != nil {
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": true,
			"message": "No attendance for today",
			"data":    nil,
		})
		return
	}

	json.NewEncoder(w).Encode(map[string]interface{}{
		"success": true,
		"message": "Today's attendance",
		"data":    attendance,
	})
}

func AttendanceHistory(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	
	type HistoryRequest struct {
		UserID string `json:"user_id"`
		Limit  int    `json:"limit"`
	}
	
	var req HistoryRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Invalid request body",
		})
		return
	}

	if req.UserID == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "User ID is required",
		})
		return
	}

	if req.Limit == 0 {
		req.Limit = 30
	}

	var attendances []models.Attendance
	if err := config.DB.Where("user_id = ?", req.UserID).
		Order("date DESC").
		Limit(req.Limit).
		Find(&attendances).Error; err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success": false,
			"error":   "Failed to fetch attendance history",
		})
		return
	}

	json.NewEncoder(w).Encode(map[string]interface{}{
		"success": true,
		"message": "Attendance history",
		"count":   len(attendances),
		"data":    attendances,
	})
}

// Helper function to format duration
func formatDuration(hours, minutes int) string {
	return fmt.Sprintf("%dh %dm", hours, minutes)
}