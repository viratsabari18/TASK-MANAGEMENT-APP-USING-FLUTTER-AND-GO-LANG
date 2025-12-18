package models

import (
	"time"
)

type Attendance struct {
	ID           string     `gorm:"type:uuid;default:uuid_generate_v4();primaryKey"`
	UserID       string     `gorm:"type:uuid;not null"`
	CheckIn      time.Time  `gorm:"not null"`
	CheckOut     *time.Time
	WorkingHours *string
	Date         time.Time  `gorm:"type:date;not null"`
	CreatedAt    time.Time  `gorm:"autoCreateTime"`
}