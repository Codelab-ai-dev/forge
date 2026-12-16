package domain

import (
	"math"
	"slices"
)

// KgPerLb converts pounds to kilograms.
const KgPerLb = 0.45359237

// ConvertWeight converts a load between "kg" and "lb" (unchanged when equal).
func ConvertWeight(w float64, from, to string) float64 {
	switch {
	case from == to:
		return w
	case from == "lb":
		return w * KgPerLb
	default:
		return w / KgPerLb
	}
}

// Round1 rounds to one decimal.
func Round1(v float64) float64 { return math.Round(v*10) / 10 }

// E1RM is the Epley estimate weight × (1 + reps / 30), defined for sets of
// 1 to 12 reps with a positive load.
func E1RM(weight float64, reps int) (float64, bool) {
	if weight <= 0 || reps < 1 || reps > 12 {
		return 0, false
	}
	return weight * (1 + float64(reps)/30), true
}

// SetSample is a completed set of one exercise, its load already converted to
// the athlete's unit (nil for unloaded work).
type SetSample struct {
	SessionID   string
	PerformedOn string
	StartedAt   int64 // unix nanoseconds, orders sessions of one day
	Weight      *float64
	Reps        *int
}

// Loaded reports whether the set counts for load statistics (weight and reps).
func (s SetSample) Loaded() bool { return s.Weight != nil && s.Reps != nil }

// ProgressPoint summarises one session of an exercise.
type ProgressPoint struct {
	SessionID   string
	PerformedOn string
	TopWeight   *float64
	TopReps     *int
	E1RM        *float64
	Volume      float64
	Sets        int
}

// Record is a personal record computed from completed sets.
type Record struct {
	Type        string // maxWeight | estimatedOneRepMax | maxRepsAtWeight
	Value       float64
	Weight      float64
	Reps        int
	PerformedOn string
	SessionID   string
}

// ExerciseStats is the progress of one exercise, values unrounded.
type ExerciseStats struct {
	Sessions        int
	LastPerformedOn string
	MaxWeight       *float64
	BestE1RM        *float64
	Points          []ProgressPoint // oldest first, at most maxPoints
	Records         []Record
}

const maxRepRecords = 5

// BuildProgress aggregates the completed sets of one exercise. Ties for a
// record go to the earliest session.
func BuildProgress(sets []SetSample, allowsE1RM bool, maxPoints int) ExerciseStats {
	var order []*ProgressPoint
	byID := map[string]*ProgressPoint{}
	var st ExerciseStats
	var maxW, bestE *Record
	repRec := map[float64]*Record{}

	// Earliest first so that ties keep the earliest achievement.
	sorted := slices.Clone(sets)
	slices.SortStableFunc(sorted, func(a, b SetSample) int {
		if a.PerformedOn != b.PerformedOn {
			return compareStrings(a.PerformedOn, b.PerformedOn)
		}
		switch {
		case a.StartedAt < b.StartedAt:
			return -1
		case a.StartedAt > b.StartedAt:
			return 1
		}
		return 0
	})
	for _, s := range sorted {
		g := byID[s.SessionID]
		if g == nil {
			g = &ProgressPoint{SessionID: s.SessionID, PerformedOn: s.PerformedOn}
			byID[s.SessionID] = g
			order = append(order, g)
		}
		g.Sets++
		if !s.Loaded() {
			continue
		}
		w, reps := *s.Weight, *s.Reps
		g.Volume += w * float64(reps)
		if w <= 0 {
			continue
		}
		if g.TopWeight == nil || w > *g.TopWeight || w == *g.TopWeight && reps > *g.TopReps {
			g.TopWeight, g.TopReps = &w, &reps
		}
		rec := Record{Weight: w, Reps: reps, PerformedOn: s.PerformedOn, SessionID: s.SessionID}
		if maxW == nil || w > maxW.Weight {
			r := rec
			r.Type, r.Value = "maxWeight", w
			maxW = &r
		}
		if allowsE1RM {
			if e, ok := E1RM(w, reps); ok {
				if g.E1RM == nil || e > *g.E1RM {
					g.E1RM = &e
				}
				if bestE == nil || e > bestE.Value {
					r := rec
					r.Type, r.Value = "estimatedOneRepMax", e
					bestE = &r
				}
			}
		}
		key := Round1(w)
		if cur := repRec[key]; cur == nil || reps > cur.Reps {
			r := rec
			r.Type, r.Value = "maxRepsAtWeight", float64(reps)
			repRec[key] = &r
		}
	}

	st.Sessions = len(order)
	if n := len(order); n > 0 {
		st.LastPerformedOn = order[n-1].PerformedOn
	}
	if maxW != nil {
		v := maxW.Weight
		st.MaxWeight = &v
	}
	if bestE != nil {
		v := bestE.Value
		st.BestE1RM = &v
	}
	start := max(0, len(order)-maxPoints)
	for _, g := range order[start:] {
		st.Points = append(st.Points, *g)
	}
	if maxW != nil {
		st.Records = append(st.Records, *maxW)
	}
	if bestE != nil {
		st.Records = append(st.Records, *bestE)
	}
	loads := make([]float64, 0, len(repRec))
	for w := range repRec {
		loads = append(loads, w)
	}
	slices.SortFunc(loads, func(a, b float64) int {
		switch {
		case a > b:
			return -1
		case a < b:
			return 1
		}
		return 0
	})
	for _, w := range loads[:min(len(loads), maxRepRecords)] {
		st.Records = append(st.Records, *repRec[w])
	}
	return st
}
