# Data dictionary

Three files, all de-identified. Participant IDs and free-text responses are not included; the open comments reported in Tables S2 and S3 are in the manuscript itself.

## `rebound-data.csv`

One row per participant (N = 163), with the columns the analysis uses. Column names follow the original survey export. Missing values are blank.

### Identifiers and assignment

| Variable | Definition | Values |
|---|---|---|
| participant | Sequential participant number (not the study ID) | 1-163 |
| session | Lunch session attended; buffet condition was assigned by session | 1-15 (one participant has no recorded session) |
| Filter 1 | Meat-eater indicator. The primary analyses use meat-eaters only | 1 = meat-eater (n = 133), 0 = non-meat-eater (n = 30) |
| BuffetCondition | Buffet served at the introductory lunch | "Vegetarian" (meat-free, n = 85), "Mixed" (meat-inclusive, n = 78) |
| FueldCondition | Food-tracking method | 1 = Fueld app (n = 82), 0 = 24-hour recall (n = 81) |

One participant who self-identified as pescetarian and logged no meat all week was miscoded as a meat-eater in the original export; `Filter 1` is corrected to 0 for them here.

### Screening and demographics

| Variable | Definition | Values |
|---|---|---|
| ScreeningDiet | Diet category chosen at screening | Omnivore, Flexitarian, Pescetarian, Vegetarian, Vegan (full response text, including the description in brackets) |
| Screening_VegSplit | Diet category in two groups | 1 = eats meat, 2 = does not |
| Age | Age in years | 18-73 |
| Gender | "How do you describe your gender?" | 1 = cis woman, 2 = cis man, 8 = prefer not to say. The survey also offered 3 non-binary, 4 trans woman, 5 trans man, 6 gender queer, 7 self-describe; nobody chose them |
| Ethnicity | Ethnic or racial group | 1 = White, 2 = South Asian, 3 = Chinese, 4 = Black, 5 = Middle Eastern / West Asian, 6 = Filipino, 7 = Southeast Asian, 8 = Korean, 9 = Japanese, 10 = Aboriginal / First Nations, 11 = Other, 12 = Multiple ethnic or racial groups, 13 = Prefer not to say |
| Income | Self-described social class | 1 = Working class, 2 = Middle class, 3 = Upper class, 4 = Prefer not to say |
| Height_cm | Self-reported height (cm) | 148-206 |
| Weight_kg | Self-reported weight (kg) | 34-122 |
| DietChange | "Are you looking to lose weight or change your diet?" | 1 = Trying to lose weight, 2 = Trying to change diet, 3 = Not sure, 4 = Not looking to make changes, 5 = Prefer not to answer, 6 = not a listed option (one participant); the analysis groups 5, 6 and missing as "Other / not reported" |

### Food frequency (FFQ), meat item

Scale: 1 = I never eat this food, 2 = 1-3 times a month, 3 = once a week, 4 = 2-4 times a week, 5 = 5-6 times a week, 6 = once a day, 7 = 2-3 times a day, 8 = 4 or more times a day.

| Variable | Definition |
|---|---|
| PreSurvey_FFQ_Meat | Meat frequency in a typical month, before the lunch. The baseline covariate for the meat-intake outcomes |
| PostSurvey_FFQ_Meat | Meat frequency in the last week, one week after the lunch |

### Food liking (VAS)

Liking of the taste of 15 photographed foods on a 0-100 slider ("not at all" to "very much"), averaged over the three foods in each category. `_Pre` is before the lunch, `_Post` one week after.

| Variable | Category |
|---|---|
| FruitVAS_Pre, FruitVAS_Post | Fruits |
| VegVAS_Pre, VegVAS_Post | Vegetables |
| MeatVAS_Pre, MeatVAS_Post | Meat |
| SweetVAS_Pre, SweetVAS_Post | Cakes and confectionery |
| CarbsVAS_Pre, CarbsVAS_Post | Carbohydrates |

### Hunger before the lunch

Rated on paper at the lunch, scored 0-4, with marks between scale points scored as decimals (see the manuscript's footnote).

| Variable | Definition |
|---|---|
| Hunger_Pre | Hunger |
| Fullness_Pre | Fullness |
| Desire_Pre | Desire to eat |

### Ratings of the lunch and of vegetarian catering

Rated at the end of the study, 1 = strongly disagree to 5 = strongly agree.

| Variable | Statement |
|---|---|
| Debrief_lunch_tasty | The lunch was tasty |
| Debrief_lunch_satiating | The lunch was satiating |
| Debrief_lunch_varied | The lunch was varied |
| Debrief_lunch_familiar | The lunch was familiar |
| Debrief_VegLunch_Environment | Many organisations offer vegetarian lunches to reduce environmental impact; do you agree with this approach? |
| Debrief_VegLunch_Inclusive | Vegetarian/vegan lunches can be more inclusive of people with different dietary requirements (religious, allergy); do you agree with offering them for this reason? |
| Debrief_VegLunch_Default | Some organisations offer vegetarian lunches as the default but allow people to opt out and request meat; do you agree with this approach? |

### Meat intake before the study

Asked in the end-of-study survey, after the questions about vegetarian catering.

| Variable | Definition | Values |
|---|---|---|
| Debrief_changemeatintake_pre | "Before participating in this study were you trying to change your meat intake?" | 1 = Strongly decrease, 2 = Decrease somewhat, 3 = Neither decrease or increase, 4 = Increase somewhat, 5 = Strongly increase, 6 = N/A, I don't eat meat |

### Tracked meat intake

From meals logged in the Fueld app or the 24-hour recall survey, reviewed by hand.

| Variable | Definition |
|---|---|
| PreLunchMeat_g | Grams of meat eaten at the introductory lunch (meat-inclusive condition only; blank for the meat-free condition and for participants who did not log the lunch) |
| EveningMeat_g | Grams of meat eaten in the 12 hours after the lunch |
| EveningMeatDummy | Any meat eaten in the 12 hours after the lunch (0/1) |
| WeekMeat_g | Total grams of meat eaten on days 2-7 |
| DaysTracked | Days (of days 2-7) with any meal logged |
| MeatPerDayWeek | Grams of meat per tracked day, days 2-7 |
| TotalEatingOccasions | Eating occasions logged on days 2-7 |
| ProportionMeatEatingOccasionsWeek | Share of eating occasions on days 2-7 that included meat |

## `lunch-sessions.csv`

One row per lunch session: `session` (1-15), `session_label` (the session's date as recorded, some as Excel date serials), and `session_size` (everyone who attended; one person in session 2 attended the lunch but provided no survey or Fueld data, so the sizes sum to 164 and `rebound-data.csv` has 163 rows).

## `meat-weight-validation.csv`

Fifty randomly chosen meat-containing meals, one row each: `fueld_g`, the grams of meat estimated by Fueld, and `nutritionist_g`, a nutritionist's independent estimate. No meal or participant identifiers.
