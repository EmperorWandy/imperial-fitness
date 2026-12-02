# Evidence Behind the App's Health Rules

Every health rule in Imperial Fitness should trace back to a source. This file lists each rule, where it lives in the app, and what supports it. References follow APA 6th edition and sit at the end.

The main source is the owner's MSc study (Akinwande, 2026), an 8-week, quasi-experimental trial of moderate aerobic exercise with pre-hypertensive primary school teachers in Education District IV, Lagos State. The app uses its protocol and formulas only. This repository is public, so no participant data and no unpublished study results are stored here.

## How to use this file

- When you add a rule to the app, add a row here and a "Why this?" note (`why.<topic>.text` and `why.<topic>.source` in `app/assets/l10n/en.json` and `pcm.json`).
- The short source line in each "Why this?" note must match a reference below.
- Prefer sources from the last 7 years. Older sources appear only where they are the original formula or classification (Karvonen, Tanaka, Borg, JNC 7), or where they come from the owner's own department.

## Rules and their sources

### Blood pressure (`docs/assessment/blood-pressure.md`, `app/lib/heart/blood_pressure.dart`)

| Rule | Value in the app | Source | "Why this?" key |
| --- | --- | --- | --- |
| Preparation: 5 minutes seated rest, back supported, feet flat, arm at heart level, right cuff size, no smoking, coffee or exercise for 30 minutes | 5 prep steps on screen | Akinwande (2026), Chapter 3; Unger et al. (2020) | `bp_method` |
| Three readings, 1 minute apart | 3 readings required | Akinwande (2026), Chapter 3 and Appendix E; Unger et al. (2020) | `bp_method` |
| Final value is the average of readings 2 and 3 | `meanOfLastTwo` | Akinwande (2026), Chapter 3 and Appendix E; Unger et al. (2020) | `bp_method` |
| Mean arterial pressure = DBP + (SBP - DBP) / 3 | `meanArterialPressure` | Akinwande (2026), Appendices E and F | `map` |
| Normal under 120/80; raised 120 to 139 / 80 to 89 | `BpLevel.normal`, `BpLevel.raised` | Akinwande (2026), eligibility criteria; Chobanian et al. (2003) | `bp_levels` |
| Raised blood pressure is common in Nigeria and often undetected | context line | Adeloye et al. (2021) | `bp_levels` |
| High from 140/90 | `BpLevel.high` | Unger et al. (2020); World Health Organization (2021) | `bp_doctor` |
| See a doctor at 140/90 or more on two separate days | `DoctorAdvice.seeDoctor` | Akinwande (2026), exclusion criterion (f) and referral; Unger et al. (2020); World Health Organization (2021) | `bp_doctor` |
| Two high days must fall within 28 days | `sustainedWindowDays` | Unger et al. (2020), confirmation over visits 1 to 4 weeks apart. Owner to confirm. | none |
| 160/100 or more: see a doctor soon | `BpLevel.veryHigh` | Unger et al. (2020), grade 2 hypertension; matches the screening draft's amber line | none |
| 180/110 or more: no exercise until cleared | `BpLevel.severe` | Unger et al. (2020), severe elevation; matches the screening draft's red line | none |
| Each 5 mmHg fall in systolic pressure cuts major cardiovascular events by about 10% | wording only | Blood Pressure Lowering Treatment Trialists' Collaboration (2021) | `bp_small_drop` |

### Heart health plan (`docs/programmes/heart-health-8-week.md`, `app/lib/heart/heart_plan.dart`)

| Rule | Value in the app | Source | "Why this?" key |
| --- | --- | --- | --- |
| Plan content: brisk walking and low-impact aerobics, 3 times a week for 8 weeks, weekly progression | `heartHealthPlan` | Akinwande (2026), Table 3.1 and Appendix D | `plan` |
| Regular moderate aerobic exercise lowers resting blood pressure | wording only | Edwards et al. (2023); Leeyio et al. (2025); Pescatello et al. (2019) | `plan` |
| Adults should build up to at least 150 minutes of moderate activity a week | wording only | Bull et al. (2020); Pescatello et al. (2019) | `plan_dose` |
| Maximum heart rate = 206.9 - (0.67 x age) | `tanakaMaxHeartRate` | Tanaka, Monahan and Seals (2001); Akinwande (2026) | `hr_zone` |
| Target heart rate = resting HR + % x (HRmax - resting HR) | `karvonenTarget` | Karvonen, Kentala and Mustala (1957); Akinwande (2026) | `hr_zone` |
| 40% to 59% of heart rate reserve is moderate intensity | plan range | American College of Sports Medicine (2021); Akinwande (2026) | `hr_zone` |
| Effort on the Borg 6 to 20 scale, 12 to 14 at the moderate stage | weekly RPE | Borg (1982); Akinwande (2026) | `effort` |
| Talk test as an in-session check | session checks | American College of Sports Medicine (2021); Akinwande (2026), Appendix D | `effort` |
| Checks at 10, 20 and 30 minutes | `checkpointMinutes` | Akinwande (2026), Table 3.2 | `effort` |
| Warm-up, conditioning moves and cool-down | session text | Akinwande (2026), Appendix D; Otinwa (2010) | `moves` |
| Aerobic dance and Nigerian music in Lagos workplace settings | wording only | Otinwa and Akinyemi (2019); Awopetu, Esan, Adebero and Ademola (2018) | `moves` |
| Stop for chest pain, severe breathlessness, dizziness or injury | stop box | Akinwande (2026), Appendix D | none |

## Points checked during this review

1. **The 5 mmHg claim.** The Blood Pressure Lowering Treatment Trialists' Collaboration (2021) reported hazard ratios of 0.91 (no previous cardiovascular disease) and 0.89 (previous cardiovascular disease) for major cardiovascular events per 5 mmHg fall in systolic pressure. That is about a 10% cut in major cardiovascular events, not in deaths from all causes. Any text that says "10% lower mortality" should be reworded.
2. **Two citations not used.** Aoko, Otinwa and Awopetu (2024) is a technology assessment of activity, sleep and fitness in children, so it does not support claims about indigenous aerobic dance. Otinwa, Jaiyesimi, Bamitale, Owolabi and Owolewa (2023) is about eating habits and nutrition in school children, so it does not support claims about cardiovascular fitness. Neither is cited by the app.
3. **Dose.** The study dose (3 x 30 minutes, about 90 minutes a week) is below the at least 150 minutes a week advised by Bull et al. (2020). The app keeps the study dose and suggests walking on other days as well.
4. **Total minutes.** The thesis text gives 720 minutes. Table 3.1 as written adds up to 675 to 690 minutes (see the plan page).
5. **Local sources.** Awopetu et al. (2018) and Otinwa and Akinyemi (2019) are described here as reported in the thesis literature review. They were not checked against the original papers because neither journal is indexed in PubMed.

## References

Adeloye, D., Owolabi, E. O., Ojji, D. B., Auta, A., Dewan, M. T., Olanrewaju, T. O., . . . Harhay, M. O. (2021). Prevalence, awareness, treatment, and control of hypertension in Nigeria in 1995 and 2020: A systematic analysis of current evidence. *Journal of Clinical Hypertension, 23*(5), 963–977. doi:10.1111/jch.14220

Akinwande, A. A. (2026). *Cardiovascular response to 8 weeks of moderate-intensity aerobic exercise among pre-hypertensive teachers in Lagos State* (Unpublished master's dissertation). University of Lagos, Lagos, Nigeria.

American College of Sports Medicine. (2021). *ACSM's guidelines for exercise testing and prescription* (11th ed.). Philadelphia, PA: Wolters Kluwer.

Awopetu, A. R., Esan, J. A., Adebero, A. S., & Ademola, V. D. (2018). Effects of six-week aerobic dance on the resting heart rate, BMI and blood glucose level of overweight female administrative staff in University of Lagos. *Journal of Research and Contemporary Issues in Human Kinetics and Health Education, 4*(1), 42–50.

Blood Pressure Lowering Treatment Trialists' Collaboration. (2021). Pharmacological blood pressure lowering for primary and secondary prevention of cardiovascular disease across different levels of blood pressure: An individual participant-level data meta-analysis. *The Lancet, 397*(10285), 1625–1636. doi:10.1016/S0140-6736(21)00590-0

Borg, G. A. V. (1982). Psychophysical bases of perceived exertion. *Medicine and Science in Sports and Exercise, 14*(5), 377–381.

Bull, F. C., Al-Ansari, S. S., Biddle, S., Borodulin, K., Buman, M. P., Cardon, G., . . . Willumsen, J. F. (2020). World Health Organization 2020 guidelines on physical activity and sedentary behaviour. *British Journal of Sports Medicine, 54*(24), 1451–1462. doi:10.1136/bjsports-2020-102955

Chobanian, A. V., Bakris, G. L., Black, H. R., Cushman, W. C., Green, L. A., Izzo, J. L., . . . Roccella, E. J. (2003). The seventh report of the Joint National Committee on Prevention, Detection, Evaluation, and Treatment of High Blood Pressure: The JNC 7 report. *JAMA, 289*(19), 2560–2572. doi:10.1001/jama.289.19.2560

Edwards, J. J., Deenmamode, A. H. P., Griffiths, M., Arnold, O., Cooper, N. J., Wiles, J. D., & O'Driscoll, J. M. (2023). Exercise training and resting blood pressure: A large-scale pairwise and network meta-analysis of randomised controlled trials. *British Journal of Sports Medicine, 57*(20), 1317–1326. doi:10.1136/bjsports-2022-106503

Karvonen, M. J., Kentala, E., & Mustala, O. (1957). The effects of training on heart rate: A longitudinal study. *Annales Medicinae Experimentalis et Biologiae Fenniae, 35*(3), 307–315.

Leeyio, T. R., Katto, N. P., Juma, F. M., Mkassy, F. I., Liwa, A. C., Matuja, S. S., . . . Konje, E. T. (2025). Aerobic activity significantly reduces blood pressure among hypertensive adults in Africa: A systematic review and meta-analysis. *Frontiers in Public Health, 13*, 1548584. doi:10.3389/fpubh.2025.1548584

Otinwa, G. O. (2010). *Walking for fitness*. Lagos, Nigeria: ARTiviit Communications.

Otinwa, G. O., & Akinyemi, J. S. (2019). Effects of Nigerian indigenous aerobic dance music on the physiological variables of female workers in Lagos metropolis. *ICHPER-SD Journal of Research, 10*(2), 8–12.

Pescatello, L. S., Buchner, D. M., Jakicic, J. M., Powell, K. E., Kraus, W. E., Bloodgood, B., . . . Piercy, K. L. (2019). Physical activity to prevent and treat hypertension: A systematic review. *Medicine and Science in Sports and Exercise, 51*(6), 1314–1323. doi:10.1249/MSS.0000000000001943

Tanaka, H., Monahan, K. D., & Seals, D. R. (2001). Age-predicted maximal heart rate revisited. *Journal of the American College of Cardiology, 37*(1), 153–156. doi:10.1016/S0735-1097(00)01054-8

Unger, T., Borghi, C., Charchar, F., Khan, N. A., Poulter, N. R., Prabhakaran, D., . . . Schutte, A. E. (2020). 2020 International Society of Hypertension global hypertension practice guidelines. *Hypertension, 75*(6), 1334–1357. doi:10.1161/HYPERTENSIONAHA.120.15026

World Health Organization. (2021). *Guideline for the pharmacological treatment of hypertension in adults*. Geneva, Switzerland: World Health Organization.

### Reviewed and not used

These two papers were cited in the thesis for claims they do not support (see point 2 above). They are listed so the check can be followed, not as support for any rule in the app.

Aoko, O. A., Otinwa, G. O., & Awopetu, A. R. (2024). Technology assessment of physical activity, sedentary behaviour and sleep patterns as correlates of health-related fitness and cognition of Nigerian children. *Journal of Research in Contemporary Issues in Human Kinetics and Health Education, 7*, 286–308.

Otinwa, G. O., Jaiyesimi, B., Bamitale, T., Owolabi, H., & Owolewa, M. (2023). Eating habits and nutrition status of Nigerian school children in rural and urban areas (NigeriaLINX pilot project). *Heliyon, 9*(7), e17564.
