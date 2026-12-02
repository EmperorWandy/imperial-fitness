# Blood Pressure: How the App Takes It, Works It Out and Reads It

This page is the rulebook for blood pressure in the app. The code is `app/lib/heart/blood_pressure.dart` and the tests are in `app/test/blood_pressure_test.dart`. If you change a number here, change it in the code too.

Blood pressure is taken in two places: the "Check blood pressure" screen, and the blood pressure step of "Log measurements". Both use the same method and both save to the same history, so the "see a doctor" rule can look across every check.

## 1. How to take it

The method copies the owner's MSc study (Akinwande, 2026, Chapter 3), which matches international guidance (Unger et al., 2020).

1. No smoking, coffee or exercise for 30 minutes before. Empty the bladder if needed.
2. Sit in a quiet room, back supported, both feet flat on the floor. Rest for 5 minutes. Do not talk.
3. Use the non-dominant arm, resting on a table so the cuff is at heart level.
4. Use a cuff that fits the arm. A cuff that is too small reads too high.
5. Take **3 readings, 1 minute apart**. Write down the top number, the bottom number and the pulse for each.

## 2. How the app works it out

| Value | Formula |
| --- | --- |
| Systolic (top) | average of readings 2 and 3 |
| Diastolic (bottom) | average of readings 2 and 3 |
| Pulse | average of readings 2 and 3 (shown only if both have a pulse) |
| Mean arterial pressure (MAP) | DBP + (SBP - DBP) / 3 |

Reading 1 is not used because it is often higher while the person settles. The app needs all three top and bottom numbers before it saves a check. Pulse is optional.

Checks on entry: top 70 to 260, bottom 40 to 150, top bigger than bottom, pulse 30 to 220. Anything outside that is treated as a typing mistake.

## 3. Levels

The higher of the two numbers decides the level.

| Level (app label) | Top (mmHg) | Bottom (mmHg) | Colour | Message |
| --- | --- | --- | --- | --- |
| Normal | under 120 | and under 80 | green | Normal range. Keep active. |
| Raised | 120 to 139 | or 80 to 89 | amber | Above normal. Moderate exercise such as the Heart health plan can bring it down. Check again in 4 weeks. |
| High | 140 to 159 | or 90 to 99 | red | High. See section 4. |
| Very high | 160 to 179 | or 100 to 109 | red | See a doctor soon. Light activity only until then. |
| Severe | 180 or more | or 110 or more | red | No exercise until a doctor says it is safe. Go to hospital now if there is also chest pain, a very bad headache, trouble breathing or weakness on one side. |

The "Raised" band is the pre-hypertension band the study screened for (120 to 139 / 80 to 89, from JNC 7; Chobanian et al., 2003). The 160/100 and 180/110 lines match the amber and red cut-offs in the onboarding and screening draft, and the 160/100 line matches grade 2 hypertension in Unger et al. (2020).

**What this settles.** Before this change, readings from 140/90 to 159/99 were shown as "Healthy". They now show as "High" in red, with the doctor rule below.

## 4. The "see a doctor" rule

Blood pressure varies from day to day, so one high reading is not a diagnosis. The study referred anyone whose screening blood pressure stayed at 140/90 or more across two separate days, and guidelines confirm high blood pressure the same way (Unger et al., 2020; World Health Organization, 2021).

| Situation | What the app says |
| --- | --- |
| First check at 140/90 to 159/99 | Check again on another day within the next week. If it is still 140/90 or more, see a doctor. |
| 140/90 or more again, on a different day, within 28 days of the last high check | See a doctor or visit a health centre, and ask them before starting the Heart health plan. |
| 160/100 or more | See a doctor soon (no second day needed). |
| 180/110 or more | No exercise until a doctor says it is safe. |

Only the latest earlier check on a different calendar day counts. Two checks on the same day do not make a high reading "sustained".

**For the owner to confirm:** the 28-day window. Unger et al. (2020) suggest confirming over 2 to 3 visits spaced 1 to 4 weeks apart, so 28 days is the outer limit of that.

## 5. Why small changes matter

In large treatment trials, every 5 mmHg fall in systolic pressure lowered the risk of major cardiovascular events (stroke, heart attack, heart failure and related deaths) by about 10% (Blood Pressure Lowering Treatment Trialists' Collaboration, 2021). The finding is about major cardiovascular events, not deaths from all causes, and the app words it that way.

Sources for every rule on this page are listed in `docs/evidence/sources.md`.
