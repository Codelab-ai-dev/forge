// Package domain holds the pure training logic shared with the web app
// (packages/domain in TypeScript): dates, periodization, session plans,
// calendar generation and the built-in seeds.
package domain

import (
	"embed"
	"encoding/json"
	"slices"
)

// The JSON files are generated from packages/domain by scripts/export-seeds.mjs.
//
//go:embed data/*.json
var data embed.FS

type WeekRule struct {
	WeekNumber          int     `json:"weekNumber"`
	PhaseNumber         int     `json:"phaseNumber"`
	MainSetsMin         int     `json:"mainSetsMin"`
	MainSetsMax         int     `json:"mainSetsMax"`
	MainRepsMin         int     `json:"mainRepsMin"`
	MainRepsMax         int     `json:"mainRepsMax"`
	RirMin              int     `json:"rirMin"`
	RirMax              int     `json:"rirMax"`
	AccessorySetsCap    int     `json:"accessorySetsCap"`
	IsDeload            bool    `json:"isDeload"`
	CardioTargetMinutes *int    `json:"cardioTargetMinutes"`
	Notes               *string `json:"notes"`
}

type PrescriptionTemplate struct {
	Role            string `json:"role"`
	BaseSets        int    `json:"baseSets"`
	BaseRepsMin     *int   `json:"baseRepsMin"`
	BaseRepsMax     *int   `json:"baseRepsMax"`
	DurationSeconds *int   `json:"durationSeconds"`
	DistanceMeters  *int   `json:"distanceMeters"`
	RestSeconds     *int   `json:"restSeconds"`
	PerSide         bool   `json:"perSide"`
	FromWeek        *int   `json:"fromWeek"`
	ToWeek          *int   `json:"toWeek"`
}

type ProgramBlueprint struct {
	Key           string              `json:"key"`
	Name          string              `json:"name"`
	Description   string              `json:"description"`
	Goals         []string            `json:"goals"`
	DurationWeeks int                 `json:"durationWeeks"`
	Phases        []PhaseBlueprint    `json:"phases"`
	Weeks         []WeekRule          `json:"weeks"`
	Templates     []TemplateBlueprint `json:"templates"`
}

type PhaseBlueprint struct {
	Number    int      `json:"number"`
	Name      string   `json:"name"`
	Goals     []string `json:"goals"`
	StartWeek int      `json:"startWeek"`
	EndWeek   int      `json:"endWeek"`
}

type TemplateBlueprint struct {
	Key            string                      `json:"key"`
	Name           string                      `json:"name"`
	Focus          *string                     `json:"focus"`
	Type           string                      `json:"type"`
	Weekday        int                         `json:"weekday"`
	IsLegDemanding bool                        `json:"isLegDemanding"`
	Exercises      []TemplateExerciseBlueprint `json:"exercises"`
	Cardio         []PlannedCardio             `json:"cardio"`
	Notes          *string                     `json:"notes"`
}

type TemplateExerciseBlueprint struct {
	ExerciseKey  *string              `json:"exerciseKey"`
	MobilityKey  *string              `json:"mobilityKey"`
	Prescription PrescriptionTemplate `json:"prescription"`
	Notes        *string              `json:"notes"`
}

type ExerciseSeed struct {
	Key                     string   `json:"key"`
	Name                    string   `json:"name"`
	Category                string   `json:"category"`
	Region                  string   `json:"region"`
	PrimaryMuscles          []string `json:"primaryMuscles"`
	SecondaryMuscles        []string `json:"secondaryMuscles"`
	LoadType                string   `json:"loadType"`
	IsUnilateral            bool     `json:"isUnilateral"`
	AllowsOneRepMaxEstimate bool     `json:"allowsOneRepMaxEstimate"`
	// Impact is the landing stress of plyometric exercises: low, moderate or high.
	Impact       string   `json:"impact"`
	Instructions string   `json:"instructions"`
	Alternatives []string `json:"alternatives"`
}

type MobilitySeed struct {
	Key             string  `json:"key"`
	Name            string  `json:"name"`
	Zone            string  `json:"zone"`
	Description     string  `json:"description"`
	Instructions    string  `json:"instructions"`
	InitialDosage   string  `json:"initialDosage"`
	CommonErrors    string  `json:"commonErrors"`
	Variants        string  `json:"variants"`
	Level           string  `json:"level"`
	SourceReference *string `json:"sourceReference"`
}

type enumSet struct {
	ExperienceLevels   []string `json:"experienceLevels"`
	CardioBaselines    []string `json:"cardioBaselines"`
	WeightUnits        []string `json:"weightUnits"`
	SessionTypes       []string `json:"sessionTypes"`
	CardioModalities   []string `json:"cardioModalities"`
	SoccerSessionKinds []string `json:"soccerSessionKinds"`
	RecoveryDecisions  []string `json:"recoveryDecisions"`
	DefaultRestSeconds int      `json:"defaultRestSeconds"`
}

var (
	ExerciseSeeds []ExerciseSeed
	MobilitySeeds []MobilitySeed
	blueprints    map[string]json.RawMessage
	Enums         enumSet
)

func load(name string, v any) {
	b, err := data.ReadFile("data/" + name)
	if err != nil {
		panic(err)
	}
	if err := json.Unmarshal(b, v); err != nil {
		panic(name + ": " + err.Error())
	}
}

func init() {
	load("exercises.json", &ExerciseSeeds)
	load("mobility.json", &MobilitySeeds)
	load("blueprints.json", &blueprints)
	load("enums.json", &Enums)
}

// Blueprint returns a fresh copy of a built-in program, or false if unknown.
func Blueprint(key string) (ProgramBlueprint, bool) {
	raw, ok := blueprints[key]
	if !ok {
		return ProgramBlueprint{}, false
	}
	var b ProgramBlueprint
	if err := json.Unmarshal(raw, &b); err != nil {
		panic(err)
	}
	return b, true
}

// BlueprintKeys lists the built-in programs, sorted.
func BlueprintKeys() []string {
	keys := make([]string, 0, len(blueprints))
	for k := range blueprints {
		keys = append(keys, k)
	}
	slices.Sort(keys)
	return keys
}
