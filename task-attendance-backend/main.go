package main

import (
	"encoding/json"
	"log"
	"net/http"
	"time"

	"github.com/gorilla/mux"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

// Models
type User struct {
	ID        string    `gorm:"type:uuid;default:uuid_generate_v4();primaryKey"`
	Name      string    `gorm:"not null"`
	Email     string    `gorm:"unique;not null"`
	Password  string    `gorm:"not null"`
	Role      string    `gorm:"not null;default:'employee'"`
	CreatedAt time.Time `gorm:"autoCreateTime"`
	UpdatedAt time.Time `gorm:"autoUpdateTime"`
}

type Attendance struct {
	ID           string     `gorm:"type:uuid;default:uuid_generate_v4();primaryKey"`
	UserID       string     `gorm:"type:uuid;not null"`
	CheckIn      time.Time  `gorm:"not null"`
	CheckOut     *time.Time
	WorkingHours *string
	Date         time.Time  `gorm:"type:date;not null"`
	CreatedAt    time.Time  `gorm:"autoCreateTime"`
}

type Task struct {
	ID          string    `gorm:"type:uuid;default:uuid_generate_v4();primaryKey"`
	Title       string    `gorm:"not null"`
	Description string
	Status      string    `gorm:"default:'pending'"`
	AssignedTo  *string   `gorm:"type:uuid"`
	CreatedAt   time.Time `gorm:"autoCreateTime"`
	UpdatedAt   time.Time `gorm:"autoUpdateTime"`
}

var DB *gorm.DB

func connectDatabase() {
	dsn := "host=localhost user=postgres password=root dbname=task_attendance_db port=5432 sslmode=disable"
	var err error
	DB, err = gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("❌ Failed to connect to database:", err)
	}
	log.Println("✅ Database connected successfully")
}

func main() {
	// Connect to database
	connectDatabase()

	// Auto migrate models
	err := DB.AutoMigrate(&User{}, &Attendance{}, &Task{})
	if err != nil {
		log.Fatal("❌ Database migration failed:", err)
	}
	log.Println("✅ Database migrations completed")

	router := mux.NewRouter()

	// Add CORS middleware
	router.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Access-Control-Allow-Origin", "*")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
			w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
			
			if r.Method == "OPTIONS" {
				w.WriteHeader(http.StatusOK)
				return
			}
			
			next.ServeHTTP(w, r)
		})
	})

	// Add logging middleware
	router.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			log.Printf("📨 %s %s", r.Method, r.URL.Path)
			next.ServeHTTP(w, r)
			log.Printf("✅ %s %s completed in %v", r.Method, r.URL.Path, time.Since(start))
		})
	})

	// Health check endpoint
	router.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]interface{}{
			"status":  "healthy",
			"message": "Task Attendance API is running",
			"time":    time.Now().Format(time.RFC3339),
		})
	}).Methods("GET")

	router.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]interface{}{
			"status":  "healthy",
			"message": "API is running",
			"time":    time.Now().Format(time.RFC3339),
		})
	}).Methods("GET")

	// Register endpoint
	router.HandleFunc("/register", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		
		var req struct {
			Name     string `json:"name"`
			Email    string `json:"email"`
			Password string `json:"password"`
			Role     string `json:"role"`
		}
		
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			w.WriteHeader(http.StatusBadRequest)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Invalid JSON format",
			})
			return
		}

		// Validate
		if req.Name == "" || req.Email == "" || req.Password == "" {
			w.WriteHeader(http.StatusBadRequest)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Name, email and password are required",
			})
			return
		}

		// Check if user exists
		var existingUser User
		if err := DB.Where("email = ?", req.Email).First(&existingUser).Error; err == nil {
			w.WriteHeader(http.StatusConflict)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Email already registered",
			})
			return
		}

		// Set default role
		if req.Role == "" {
			req.Role = "employee"
		}

		// Create user
		user := User{
			Name:     req.Name,
			Email:    req.Email,
			Password: req.Password,
			Role:     req.Role,
		}

		if err := DB.Create(&user).Error; err != nil {
			w.WriteHeader(http.StatusInternalServerError)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Failed to create user",
			})
			return
		}

		// Success response
		w.WriteHeader(http.StatusCreated)
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success":  true,
			"message":  "User registered successfully",
			"user_id":  user.ID,
			"name":     user.Name,
			"email":    user.Email,
			"role":     user.Role,
		})
	}).Methods("POST")

	// Login endpoint
	router.HandleFunc("/login", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		
		var req struct {
			Email    string `json:"email"`
			Password string `json:"password"`
		}
		
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			w.WriteHeader(http.StatusBadRequest)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Invalid JSON format",
			})
			return
		}

		// Find user
		var user User
		if err := DB.Where("email = ?", req.Email).First(&user).Error; err != nil {
			w.WriteHeader(http.StatusUnauthorized)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Invalid email or password",
			})
			return
		}

		// Check password
		if user.Password != req.Password {
			w.WriteHeader(http.StatusUnauthorized)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Invalid email or password",
			})
			return
		}

		// Success
		json.NewEncoder(w).Encode(map[string]interface{}{
			"success":  true,
			"message":  "Login successful",
			"user_id":  user.ID,
			"name":     user.Name,
			"email":    user.Email,
			"role":     user.Role,
		})
	}).Methods("POST")

	// Check-in endpoint
	router.HandleFunc("/attendance/check-in", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		
		var req struct {
			UserID string `json:"user_id"`
		}
		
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
		var existing Attendance
		if err := DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&existing).Error; err == nil {
			w.WriteHeader(http.StatusBadRequest)
			json.NewEncoder(w).Encode(map[string]interface{}{
				"success": false,
				"error":   "Already checked in today",
			})
			return
		}

		// Create attendance record
		attendance := Attendance{
			UserID:  req.UserID,
			CheckIn: time.Now(),
			Date:    today,
		}

		if err := DB.Create(&attendance).Error; err != nil {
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
	}).Methods("POST")

	// Check-out endpoint
	router.HandleFunc("/attendance/check-out", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		
		var req struct {
			UserID string `json:"user_id"`
		}
		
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
		var attendance Attendance
		if err := DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&attendance).Error; err != nil {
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

		if err := DB.Save(&attendance).Error; err != nil {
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
	}).Methods("POST")

	// Today's attendance endpoint
	router.HandleFunc("/attendance/today", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		
		var req struct {
			UserID string `json:"user_id"`
		}
		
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

		var attendance Attendance
		if err := DB.Where("user_id = ? AND date = ?", req.UserID, today).First(&attendance).Error; err != nil {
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
	}).Methods("POST")

	// Test endpoint
	router.HandleFunc("/test", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]interface{}{
			"message": "Backend is working!",
			"success": true,
			"time":    time.Now().Format(time.RFC3339),
		})
	}).Methods("GET")

	log.Println("🚀 Server running on port 8082")
	
	server := &http.Server{
		Addr:         ":8082",
		Handler:      router,
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}
	
	if err := server.ListenAndServe(); err != nil {
		log.Fatal("❌ Server failed to start: ", err)
	}
}

func formatDuration(hours, minutes int) string {
	return string(rune(hours)) + "h " + string(rune(minutes)) + "m"
}