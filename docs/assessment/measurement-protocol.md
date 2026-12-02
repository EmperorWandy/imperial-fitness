# Imperial Fitness: Body Measurement Protocol

This is the standard way every Imperial Fitness client is measured. The app's "Log measurements" screen should walk the user through these steps in this order, so readings from different weeks can be compared fairly.

Repeat the full set at the first assessment and every 4 weeks after.

## 1. Before measuring

1. Measure in the morning, after the toilet and before eating or drinking.
2. Wear light, fitted clothing. Take readings on bare skin where possible.
3. Use a soft, non-stretch tape. Keep it level, snug on the skin but not pressing in.
4. Stand relaxed, feet together, and breathe out normally before each reading.
5. Take each reading twice. If the two differ by more than 0.5 in (1 cm), take a third and use the average of the closest two.
6. Record the unit (inches or cm) and keep it the same at every assessment.
7. Record the date and time.

## 2. Basics

| Measure | How to take it | Sides |
| --- | --- | --- |
| Height | Barefoot, back against a wall, eyes looking straight ahead | One |
| Weight (kg) | Same scale each time, light clothing | One |
| Resting heart rate (bpm) | Seated, after 5 min quiet rest, count beats for 60 s | One |
| Blood pressure (mmHg) | Seated, after the 5 min rest, arm supported at heart level. 3 readings 1 min apart; the average of the 2nd and 3rd is saved (see blood-pressure.md) | One |
| Wingspan | Arms out level at shoulder height, fingertip to fingertip. First visit only | One |

## 3. Upper body

| Site | How to take it | Sides |
| --- | --- | --- |
| Neck | Just below the Adam's apple | One |
| Shoulders | Around the widest point of both shoulders, arms relaxed | One |
| Chest (around) | At nipple level, after a normal breath out | One |
| Chest (across) | Nipple to nipple, front only | One |
| Back | Across the widest point of the lats | One |
| Trapezius | From the base of the neck to the edge of the shoulder | One |
| Bicep (relaxed) | Midway between shoulder and elbow, arm hanging | Left and right |
| Bicep (flexed) | Widest point, elbow bent at 90 degrees | Left and right |
| Forearm | Widest point, arm hanging, hand relaxed | Left and right |
| Wrist | Just above the wrist bone | Left and right |

## 4. Midsection

| Site | How to take it | Sides |
| --- | --- | --- |
| Waist | Narrowest point, usually just above the navel | One |
| Stomach | At the navel | One |
| Hip | Widest point of the buttocks, feet together | One |

## 5. Lower body

| Site | How to take it | Sides |
| --- | --- | --- |
| Upper thigh | Just below the glute fold | Left and right |
| Mid-thigh | Halfway between hip crease and top of the kneecap | Left and right |
| Knee | Across the middle of the kneecap, leg straight | Left and right |
| Calf | Widest point, weight on both feet | Left and right |
| Ankle | Narrowest point above the ankle bone | Left and right |

## 6. Skinfolds (callipers, mm)

Take all folds on the right side, standing relaxed. Pinch the fold, place the callipers 1 cm away and read after 2 seconds. Take 2 readings per site and record the average.

| Site | How to take it | Used for |
| --- | --- | --- |
| Chest | Diagonal fold, halfway between armpit and nipple | Men |
| Abdomen | Vertical fold, 2 cm to the right of the navel | Men |
| Thigh | Vertical fold at the front, halfway between hip crease and kneecap | Men and women |
| Triceps | Vertical fold at the back of the arm, halfway between shoulder and elbow | Women |
| Suprailiac | Diagonal fold just above the front of the hip bone | Women |

Callipers are optional in the app. Users without them get a tape-only body fat estimate instead (see `indicators.md`).

## 7. After measuring

1. Note anything that could affect the readings: a late meal, poor sleep, a hard session the day before, illness, or a change of tape position.
2. Set the next assessment date (4 weeks later).

## Notes for the app

- The full field list, with units and sides, is in `measurement-fields.json`.
- Show the "how to take it" text on each input screen, ideally with a simple diagram.
- Flag a left/right difference of more than 0.5 in (1.3 cm) on any limb, as it can point to an imbalance or an old injury.
- Waist is the most useful single number for fat loss. Show it on the home screen and chart it over time.
