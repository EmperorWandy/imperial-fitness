# Imperial Fitness: Calculated Indicators

These are the numbers the app works out from the measurement protocol. Each one lists the formula, the inputs it needs and how to read the result.

Heights are in metres and weights in kilograms unless stated.

## 1. Body Mass Index (BMI)

```
BMI = weight_kg / (height_m ^ 2)
```

| BMI | Category |
| --- | --- |
| Under 18.5 | Underweight |
| 18.5 to 24.9 | Healthy |
| 25.0 to 29.9 | Overweight |
| 30.0 and over | Obese |

BMI cannot tell muscle from fat, so muscular users can show as "overweight". Always show BMI next to waist and body fat figures, never on its own.

## 2. Waist-to-height ratio

```
WHtR = waist / height   (same units for both)
```

| WHtR | Meaning |
| --- | --- |
| Under 0.5 | Healthy |
| 0.5 to 0.59 | Increased health risk |
| 0.6 and over | High health risk |

Simple message for users: keep your waist to less than half your height.

## 3. Waist circumference

| Group | Increased risk | Substantially increased risk |
| --- | --- | --- |
| Men | Over 94 cm (37 in) | Over 102 cm (40 in) |
| Women | Over 80 cm (31.5 in) | Over 88 cm (34.5 in) |

## 4. Waist-to-hip ratio

```
WHR = waist / hip
```

Raised risk at 0.90 or above for men and 0.85 or above for women.

## 5. Body fat: tape-only estimate (US Navy method)

For users without callipers. All measurements in **inches**.

```
Men:   %BF = 86.010 * log10(waist - neck) - 70.041 * log10(height) + 36.76
Women: %BF = 163.205 * log10(waist + hip - neck) - 97.684 * log10(height) - 78.387
```

Accuracy is roughly plus or minus 3 to 4 percentage points. Label it "estimate" in the app.

## 6. Body fat: skinfold method (Jackson-Pollock 3-site)

`S` is the sum of the three skinfolds in mm and `age` is in years.

```
Men (chest, abdomen, thigh):
  BD = 1.10938 - 0.0008267*S + 0.0000016*S^2 - 0.0002574*age

Women (triceps, suprailiac, thigh):
  BD = 1.0994921 - 0.0009929*S + 0.0000023*S^2 - 0.0001392*age

Then (Siri equation):
  %BF = (495 / BD) - 450
```

Use the skinfold result in preference to the tape estimate when both are available.

## 7. Fat mass, lean mass and FFMI

```
fat_mass_kg  = weight_kg * (%BF / 100)
lean_mass_kg = weight_kg - fat_mass_kg
FFMI         = lean_mass_kg / (height_m ^ 2)
FFMI_norm    = FFMI + 6.1 * (1.8 - height_m)
```

FFMI shows how much muscle a user carries for their height. It explains why a muscular user with a high BMI may not need to lose much weight.

## 8. Target weight at a chosen body fat

Useful for setting goals that keep current muscle:

```
target_weight_kg = lean_mass_kg / (1 - target_%BF / 100)
```

Example: 70 kg lean mass at a 18% target gives 70 / 0.82 = 85.4 kg.

## 9. Ape index (wingspan to height)

```
ape_index = wingspan - height   (same units)
```

A positive value means long arms. That helps pulling lifts such as deadlifts and rows, and makes pressing harder. The app can use it to adjust exercise suggestions.

## 10. Left/right difference

```
difference = abs(left - right)
```

Flag any limb with a difference of more than 0.5 in (1.3 cm).

## Display rules

- Lead with waist and waist-to-height, since these matter most for health.
- Show trends over at least two assessments before calling progress "good" or "slow".
- Never show a health category without a short plain-English line on what it means and what to do next.
- Offer the text in English and Nigerian Pidgin.
