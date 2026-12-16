package api

import (
	"slices"

	"forge/server/domain"
)

// mutation is one queued change (SessionMutation in api.ts). Only the fields
// of its type are set.
type mutation struct {
	ID        string
	At        string
	SessionID string
	Type      string

	// completeSet
	SessionExerciseID string
	SetID             *string
	NewSetID          string
	Weight            *float64
	Unit              *string
	Reps              *int
	DurationSeconds   *int
	DistanceMeters    *int
	Rir               *int
	// undoSet
	UndoSetID string
	// setNote (notes is shared with the logs), substituteExercise
	NoteSetID  string
	ExerciseID string
	// rests
	Seconds      int
	DeltaSeconds int
	// startCardio, startStrength, logs, calendar
	ScheduledID string
	Name        string
	PerformedOn Date
	// finishCardio
	Modality       string
	CardioDistance *float64
	Rpe            *int
	// startStrength
	ExerciseIDs []string
	SetIDs      [][]string
	// logMobility, logSoccer
	Completed []string
	Notes     *string
	Kind      string
	// moveScheduled
	Date Date
}

var mutationTypes = []string{"completeSet", "undoSet", "startRest", "adjustRest", "toggleRestPause", "clearRest",
	"pause", "resume", "finishStrength", "startCardio", "finishCardio", "discard", "startStrength", "logMobility",
	"logSoccer", "moveScheduled", "skipScheduled", "restoreScheduled", "setNote", "sessionNote", "substituteExercise"}

func parseMutation(f *fields) (*mutation, error) {
	before := len(*f.errs)
	typ := f.str("type", 0, 0)
	if len(*f.errs) > before || !slices.Contains(mutationTypes, typ) {
		*f.errs = (*f.errs)[:before]
		f.fail("type", "Invalid input: expected one of "+joinPipe(mutationTypes))
		return nil, f.done()
	}
	m := &mutation{Type: typ, ID: f.uuid("id"), At: f.instant("at"), SessionID: f.uuid("sessionId")}
	switch typ {
	case "completeSet":
		m.SessionExerciseID = f.uuid("sessionExerciseId")
		m.SetID = f.nullableUUID("setId")
		m.NewSetID = f.uuid("newSetId")
		m.Weight = f.nullableNum("weight", 0, 2000, false)
		if raw, isNull, ok := f.get("unit"); ok && !isNull {
			var u string
			if f.decode("unit", raw, &u, "string") {
				if !slices.Contains(domain.Enums.WeightUnits, u) {
					f.fail("unit", "Invalid option")
				}
				m.Unit = &u
			}
		}
		m.Reps = f.nullableInt("reps", 0, 1000)
		m.DurationSeconds = f.nullableInt("durationSeconds", 0, 86400)
		m.DistanceMeters = f.nullableInt("distanceMeters", 0, 100000)
		m.Rir = f.optionalNullableInt("rir", 0, 10)
	case "undoSet":
		m.UndoSetID = f.uuid("setId")
	case "setNote":
		m.NoteSetID = f.uuid("setId")
		m.Notes = f.nullableStr("notes", 500)
	case "sessionNote":
		m.Notes = f.nullableStr("notes", 2000)
	case "substituteExercise":
		m.SessionExerciseID = f.uuid("sessionExerciseId")
		m.ExerciseID = f.uuid("exerciseId")
	case "startRest":
		m.Seconds = f.integer("seconds", 1, 3600)
	case "adjustRest":
		m.DeltaSeconds = f.integer("deltaSeconds", -3600, 3600)
	case "startCardio":
		m.ScheduledID = f.uuid("scheduledId")
		m.Name = f.str("name", 1, 200)
		m.PerformedOn = f.date("performedOn")
	case "finishCardio":
		m.Modality = f.enum("modality", domain.Enums.CardioModalities)
		m.CardioDistance = f.nullableNum("distanceMeters", 0, 500000, false)
		m.Rpe = f.nullableInt("rpe", 1, 10)
	case "startStrength":
		m.ScheduledID = f.uuid("scheduledId")
		m.PerformedOn = f.date("performedOn")
		m.ExerciseIDs = f.uuidArray("exerciseIds", 60)
		m.SetIDs = f.uuidMatrix("setIds", 60, 30)
	case "logMobility":
		m.ScheduledID = f.uuid("scheduledId")
		m.PerformedOn = f.date("performedOn")
		m.DurationSeconds = f.nullableInt("durationSeconds", 0, 6*3600)
		m.Completed = f.uuidArray("completed", 60)
		m.Notes = f.nullableStr("notes", 1000)
	case "logSoccer":
		m.ScheduledID = f.uuid("scheduledId")
		m.PerformedOn = f.date("performedOn")
		m.Kind = f.enum("kind", domain.Enums.SoccerSessionKinds)
		d := f.integer("durationSeconds", 60, 6*3600)
		m.DurationSeconds = &d
		m.Rpe = f.nullableInt("rpe", 1, 10)
		m.Notes = f.nullableStr("notes", 1000)
	case "moveScheduled":
		m.ScheduledID = f.uuid("scheduledId")
		m.Date = f.date("date")
	case "skipScheduled", "restoreScheduled":
		m.ScheduledID = f.uuid("scheduledId")
	}
	return m, f.done()
}

func joinPipe(v []string) string {
	out := ""
	for i, s := range v {
		if i > 0 {
			out += "|"
		}
		out += s
	}
	return out
}
