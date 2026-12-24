package api

func (s *Server) routes() {
	h := s.handle
	h("GET /api/health", func(*request) (any, error) { return map[string]bool{"ok": true}, nil })

	// Auth
	h("POST /api/auth/register", s.limited(s.register))
	h("POST /api/auth/login", s.limited(s.login))
	h("POST /api/auth/logout", s.logout)
	h("GET /api/auth/me", s.me)
	h("GET /api/auth/config", s.authConfig)

	// Account (account.go)
	h("POST /api/auth/verify/send", s.sendVerification)
	h("POST /api/auth/verify", s.verifyEmail)
	h("POST /api/auth/password/forgot", s.limited(s.forgotPassword))
	h("POST /api/auth/password/reset", s.limited(s.resetPassword))
	h("POST /api/auth/password/change", s.limited(s.changePassword))
	h("GET /api/account/export", s.exportAccount)
	h("POST /api/account/import", s.importAccount)
	h("POST /api/account/delete", s.limited(s.deleteAccount))
	h("POST /api/client-errors", s.clientError)

	// Coach (coach.go)
	h("POST /api/coach/enable", s.enableCoach)
	h("POST /api/coach/invites", s.createInvite)
	h("GET /api/coach/invites", s.listInvites)
	h("DELETE /api/coach/invites/{code}", s.deleteInvite)
	h("GET /api/coach/athletes", s.coachAthletes)
	h("DELETE /api/coach/athletes/{athleteId}", s.dropAthlete)
	h("GET /api/invites/{code}", s.previewInvite)
	h("POST /api/invites/{code}/accept", s.acceptInvite)
	h("GET /api/athlete/coaches", s.athleteCoaches)
	h("DELETE /api/athlete/coaches/{linkId}", s.removeCoach)

	// Program editor & coach library (programs_edit.go)
	h("GET /api/programs/blueprints", s.listBlueprints)
	h("GET /api/programs/{id}/document", s.programDocument)
	h("PUT /api/programs/{id}/document", s.saveProgramDocument)
	h("POST /api/programs/{id}/duplicate", s.duplicateProgram)
	h("POST /api/programs/drafts", s.draftFromBlueprint)
	h("POST /api/programs/{id}/archive", s.archiveProgram)
	h("DELETE /api/programs/{id}", s.deleteProgram)
	h("GET /api/coach/programs", s.coachPrograms)
	h("POST /api/coach/programs", s.createCoachProgram)
	h("POST /api/coach/athletes/{athleteId}/assign", s.assignProgram)

	// AI analysis (ai.go, ai_program.go)
	h("GET /api/ai/config", s.aiConfigRoute)
	h("GET /api/science/{weekStart}", s.science)
	h("POST /api/science/{weekStart}", s.science)
	h("POST /api/ai/consent", s.aiConsentRoute)
	h("GET /api/ai/sessions/{sessionId}/summary", s.getSessionSummary)
	h("POST /api/ai/sessions/{sessionId}/summary", s.postSessionSummary)
	h("GET /api/ai/weekly", s.listWeekly)
	h("GET /api/ai/weekly/{weekStart}", s.getWeekly)
	h("POST /api/ai/weekly/{weekStart}", s.postWeekly)
	h("POST /api/ai/program", s.postAIProgram)

	// Connections for other assistants: OAuth consent and personal keys (oauth.go, mcp.go)
	h("GET /api/oauth/authorize", s.describeAuthorize)
	h("POST /api/oauth/authorize", s.answerAuthorize)
	h("GET /api/mcp/connections", s.listConnections)
	h("POST /api/mcp/keys", s.createKey)
	h("DELETE /api/mcp/connections/{id}", s.deleteConnection)

	// Onboarding & athlete
	h("POST /api/onboarding", s.onboarding)
	h("PUT /api/athlete", s.updateAthlete)
	h("GET /api/athlete/latest-weight", s.latestWeight)
	h("GET /api/athlete/measurements", s.listMeasurements)
	h("POST /api/athlete/measurements", s.addMeasurement)
	h("DELETE /api/athlete/measurements/{id}", s.deleteMeasurement)

	// Recovery check-ins
	h("GET /api/recovery/checkins", s.listCheckins)
	h("GET /api/recovery/checkins/{date}", s.getCheckin)
	h("PUT /api/recovery/checkins/{date}", s.putCheckin)
	h("POST /api/recovery/checkins/{date}/decision", s.checkinDecision)

	// Progress & history
	h("GET /api/progress/exercises", s.exerciseSummaries)
	h("GET /api/progress/exercises/{id}", s.exerciseProgress)
	h("GET /api/progress/weekly", s.weeklyProgress)
	h("GET /api/history/sessions", s.historySessions)

	// Programs
	h("GET /api/programs", s.listPrograms)
	h("GET /api/programs/active", s.activeProgram)
	h("GET /api/programs/{id}", s.programDetail)
	h("POST /api/programs/import", s.importProgram)
	h("POST /api/programs/{id}/start", s.startProgram)
	h("POST /api/programs/{id}/pause", s.pauseProgram)
	h("POST /api/programs/{id}/activate", s.activateProgram)

	// Scheduled workouts
	h("GET /api/scheduled/{id}", s.getScheduled)
	h("GET /api/scheduled/{id}/plan", s.scheduledPlan)
	h("GET /api/scheduled/{id}/open/{type}", s.openSessionRoute)
	h("GET /api/scheduled/{id}/activity", s.activityLogged)
	h("GET /api/scheduled/{id}/cardio", s.cardioLogged)

	// Live sessions
	h("POST /api/sessions/strength", s.startStrengthRoute)
	h("GET /api/sessions/{id}/live", s.liveRoute)
	h("POST /api/mutations", s.mutationsRoute)

	// Web Push
	h("GET /api/push/config", s.pushConfig)
	h("POST /api/push/subscriptions", s.pushSubscribe)
	h("POST /api/push/subscriptions/remove", s.pushRemove)
	h("POST /api/push/test", s.pushTest)

	// Library
	h("GET /api/library/exercises", s.listExercises)
	h("GET /api/library/exercises/{id}/alternatives", s.exerciseAlternatives)
	h("GET /api/library/mobility", s.listMobility)

	h("/api/", func(*request) (any, error) { return nil, notFound("Route") })
}
