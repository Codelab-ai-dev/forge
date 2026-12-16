package domain

// Recovery statuses and reasons, as in RecoveryStatus and RecoveryReason of
// packages/domain. The rules are a training heuristic, not medical advice.
const (
	RecoveryNormal   = "normal"
	RecoveryCaution  = "caution"
	RecoveryPriority = "priorityRecovery"
)

// RecoveryAnswers are the answers of a check-in that feed the assessment;
// nil means unanswered.
type RecoveryAnswers struct {
	SleepHours               *float64
	SleepQuality             *int
	Energy                   *int
	Fatigue                  *int
	Soreness                 *int
	Stress                   *int
	JointDiscomfort          bool
	DiscomfortAltersMovement bool
}

// AssessRecovery returns the status and the reasons behind it: priority
// reasons first, then cautions, each group in a fixed order. Missing answers
// add no reason. The result is never nil.
//
//   - priorityRecovery: movementLimited (joint discomfort that alters
//     movement), veryShortSleep (< 5 h), severeSoreness (>= 8) or three or
//     more caution reasons.
//   - caution: shortSleep (5 to < 6.5 h), poorSleepQuality (<= 2), lowEnergy
//     (<= 2), highFatigue (>= 4), soreness (6 to 7), highStress (>= 4) or
//     jointDiscomfort.
//   - normal otherwise.
func AssessRecovery(a RecoveryAnswers) (status string, reasons []string) {
	reasons = []string{}
	if a.JointDiscomfort && a.DiscomfortAltersMovement {
		reasons = append(reasons, "movementLimited")
	}
	if a.SleepHours != nil && *a.SleepHours < 5 {
		reasons = append(reasons, "veryShortSleep")
	}
	if a.Soreness != nil && *a.Soreness >= 8 {
		reasons = append(reasons, "severeSoreness")
	}
	priority := len(reasons)

	if a.SleepHours != nil && *a.SleepHours >= 5 && *a.SleepHours < 6.5 {
		reasons = append(reasons, "shortSleep")
	}
	if a.SleepQuality != nil && *a.SleepQuality <= 2 {
		reasons = append(reasons, "poorSleepQuality")
	}
	if a.Energy != nil && *a.Energy <= 2 {
		reasons = append(reasons, "lowEnergy")
	}
	if a.Fatigue != nil && *a.Fatigue >= 4 {
		reasons = append(reasons, "highFatigue")
	}
	if a.Soreness != nil && *a.Soreness >= 6 && *a.Soreness <= 7 {
		reasons = append(reasons, "soreness")
	}
	if a.Stress != nil && *a.Stress >= 4 {
		reasons = append(reasons, "highStress")
	}
	if a.JointDiscomfort {
		reasons = append(reasons, "jointDiscomfort")
	}
	cautions := len(reasons) - priority

	switch {
	case priority > 0 || cautions >= 3:
		return RecoveryPriority, reasons
	case cautions > 0:
		return RecoveryCaution, reasons
	}
	return RecoveryNormal, reasons
}
