# Heart Health Plan: 8 Weeks of Moderate Aerobic Exercise

This is the plan behind the app's "Heart health plan" screen. It is the exercise programme from the owner's MSc study of pre-hypertensive primary school teachers in Education District IV, Lagos State (Akinwande, 2026, Table 3.1 and Appendix D). Only the protocol is reproduced here. No participant data or study results are kept in this repository.

The app's copy of these numbers is `app/lib/heart/heart_plan.dart`. A test (`app/test/heart_plan_test.dart`) checks that the weekly table below and the code agree, so change both together.

## Who it is for

Adults whose resting blood pressure sits in the raised band (120/80 to 139/89 mmHg) and who are not taking blood pressure medicine. That mirrors the study's inclusion rules. People with a sustained reading of 140/90 or more on two separate days were referred to a doctor rather than enrolled, and the app does the same (see `docs/assessment/blood-pressure.md`).

**Mode:** brisk walking and low-impact aerobics (one foot always on the ground).
**Equipment:** none. A heart rate monitor helps but is not required.
**Frequency:** 3 sessions a week for 8 weeks (24 sessions).
**Session:** 5 min warm-up, a conditioning block of 20 to 30 min, 5 min cool-down.

## Weekly progression

Week 0 is the starting blood pressure check (three readings, average of the 2nd and 3rd). Repeat the check after week 8 to see the change.

| Week | Intensity (% HRR) | Conditioning | Sessions | Target RPE (6 to 20) |
| --- | --- | --- | --- | --- |
| 1 | 40% to 42% | 20 min | 3 | 11 |
| 2 | 42% to 45% | 25 to 30 min | 3 | 11 to 12 |
| 3 | 45% to 50% | 30 min | 3 | 12 |
| 4 | 50% to 55% | 30 min | 3 | 12 to 13 |
| 5 | 52% to 57% | 30 min | 3 | 13 |
| 6 | 54% to 58% | 30 min | 3 | 13 |
| 7 | 55% to 59% | 30 min | 3 | 13 to 14 |
| 8 | 55% to 59% | 30 min | 3 | 13 to 14 |

Phases: weeks 1 and 2 are familiarisation ("Getting started" in the app), weeks 3 and 4 are progression ("Building up") and weeks 5 to 8 are maintenance ("Keeping it up").

**Note on total time.** The thesis text gives 720 minutes over 24 sessions. That figure assumes 30 minutes in every session. Following Table 3.1 as written (20 minutes in week 1 and 25 to 30 in week 2), the total is 675 to 690 minutes. The owner may want to align the two in the thesis.

## Target heart rate

The app works out each user's zone with the same formulas the study used:

- Maximum heart rate (Tanaka): HRmax = 206.9 - (0.67 x age)
- Heart rate reserve: HRR = HRmax - resting HR
- Target heart rate (Karvonen): resting HR + (% x HRR)

Worked example, age 50, resting heart rate 70 bpm: HRmax = 173.4, HRR = 103.4, so week 1 (40% to 42%) is 111 to 113 bpm and weeks 7 and 8 (55% to 59%) are 127 to 131 bpm.

The app takes resting heart rate from the pulse of the last blood pressure check when there is one, otherwise from the last "Log measurements" session, and lets the user change it.

## Session content

| Part | What to do |
| --- | --- |
| Warm-up (5 min) | Marching on the spot and travelling, heel-to-toe walking, shoulder rolls and arm circles, gentle trunk rotations, calf, hamstring and hip flexor mobility, ankle circles. Low effort, easing the heart rate towards the zone. |
| Conditioning (20 to 30 min) | Brisk walking at the week's target, mixed with low-impact moves: marching with arm swing, step-touch and double step-touch, heel digs with reaching arms, toe taps front and side, alternating knee lifts with arm pulls, grapevine, side steps and step-and-tap, low-impact mambo, hamstring curls, gentle squats. Moderate-tempo music. |
| Cool-down (5 min) | Slow walking, then static stretches for calves, hamstrings, quadriceps, hip flexors, chest and shoulders, each held 20 to 30 seconds. |

The conditioning content in the study was adapted from Otinwa's (2010) walking-for-fitness guidance.

## Checks during each session

At minutes 10, 20 and 30 of the conditioning block:

1. **Heart rate** inside the week's target zone.
2. **Effort (Borg RPE, 6 to 20)** at the week's target, 11 early on and 12 to 14 from week 3.
3. **Talk test**: able to speak in short sentences, but not sing.

Users without a heart rate monitor can rely on the effort scale and the talk test.

## Stop signs

Stop at once for chest pain, severe breathlessness, dizziness or injury. Chest pain that does not settle with rest needs medical help straight away. These are the stop rules from the study's instructor notes (Appendix D).

## How the app applies the blood pressure result

- Last check 140/90 or more on two different days: warning at the top of the plan to see a doctor first.
- Last check 160/100 or more: see a doctor before starting.
- Last check 180/110 or more: do not start until a doctor says it is safe.

## Practical notes for users

- The study dose is 3 sessions a week. Adults are advised to build up to at least 150 minutes of moderate activity a week (Bull et al., 2020), so extra walking on the other days adds to the benefit.
- The moves can be done to music the user enjoys, Nigerian music included, at a steady medium beat. Aerobic dance to Nigerian indigenous music has been studied with female workers in Lagos (Otinwa & Akinyemi, 2019).

Sources for every rule on this page are listed in `docs/evidence/sources.md`.
