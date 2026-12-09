# Fixes and angle: Papo against Duolingo

Sample: **467 reviews from 6 sources**, collected 2026-11-23.
- 200 from App Store US, plus 50 each from Egypt, Saudi Arabia and the UAE, all through Apple's official RSS feed. They run from 2026-09-26 to 2026-11-21.
- 19 from Google Play in Arabic. These were read in the browser and are mostly 1-star, newest first. The Play listing shows 52.1M ratings with an average of 4.7.
- 98 Hacker News comments, through the Algolia API.

The ranking comes from `reviews.py` with `replica/themes-papo.json`, and every quote is linked in `feedback.md`.

**Caveats**
- These are mostly recent reviews, not a representative survey.
- Each theme is a keyword match, so it can include noise. For example, "Talk with other learners" mostly matched complaints about Duolingo *messages* (notifications), not requests to chat.

## 1. What they hate

| # | Problem | Reviews | Sources | Quote |
|---|---|---|---|---|
| 1 | Speaking and real conversation are weak (the mic mishears, it doesn't build fluency). This theme is broad and partly noise. | 54 | 6 | "When you speak it writes whatever it wants." ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14819270002)) |
| 2 | Too much game, not enough teaching (rewards, outfits, timers, streak pressure) | 39 | 4 | "I want to learn a language, not play games." ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14819110296)) |
| 3 | No grammar explanations, or wrong ones: "it doesn't really teach" | 27 | 3 | "The explanations are wrong most of the time." ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14819270002)) |
| 4 | Energy and hearts stop learning | 25 | 6 | "تطبيق كويس بس عيبه الطاقه بتخلص بسرعه" ([link](https://play.google.com/store/apps/details?id=com.duolingo&hl=ar&reviewId=d39dd4d8-139a-4d12-a840-9a3468f6933b)) |
| 5 | Ads, including for paying users | 23 | 5 | "Ads in SuperDuolingo ruin experience." ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14818602089)) |
| 6 | Stuck at beginner level, repetitive | 23 | 5 | "It is very basic I need a conversation or something very hard." ([link](https://apps.apple.com/eg/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14749487834)) |
| 7 | Paywalls and price | 15 | 4 | See feedback.md |
| 8 | Creepy or pushy notifications | 7 | 5 | "It was sending me messages at 12:00 am every night." ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14818665631)) |

## 2. What is missing (asked for by name)

- **An AI chat without the paywall** (thin: 1 clear review): "Please add like a chat where you can just chat with Duolingo without having to get super or max" ([link](https://apps.apple.com/us/app/duolingo-language-lessons/id570060128?see-all=reviews#review-14818265670)).
- **Real conversation or harder content** (6 reviews / 5 sources, inside theme 6).
- **Human tutors and live classes** (19 reviews / 2 sources, mostly Hacker News, so thin-ish): people leave Duolingo for italki or real classes.
- **Exam or certificate prep** (thin: 6 reviews, Hacker News only).

## 3. What is unsolved (positioning)

- **Arabic speakers learning German for a real goal** (Goethe, a visa, work): Duolingo teaches German from English, and its Arabic UI only covers the English course.
- **Learners past A1** who need explanation and conversation, not more games.

## Fix plan (added to features.csv as `original = no`)

| Fix | Size | Skill | Evidence | Design status |
|---|---|---|---|---|
| No energy or hearts, unlimited practice; mistakes come back at the end of the lesson | S | build | 25 / 6 | Designed ✓ |
| "Why it's wrong" in Arabic on every mistake | M | build | 27 / 3 | Designed ✓ |
| Papo AI: free text and voice chat | M | backend | thin plus theme 1 | Designed ✓ |
| Voice call with Papo plus pronunciation feedback | L | backend | 54 / 6 | **Not designed** |
| Live classes with a human teacher | L | backend | 19 / 2 | Designed ✓ |
| Goethe readiness score and exam countdown | M | build | thin (audience-driven) | Partial |
| Calm reminders at a time the user picks | S | build | 7 / 5 | Partial |
| Short, skippable lesson-end rewards | S | build | 39 / 4 | **Not done**: our lesson end still has a streak screen plus gems |

## The angle

1. **(Recommended)** For Arabic speakers learning German for Goethe or a visa, who are tired of an app that's "a game and doesn't teach", Papo explains every mistake in Arabic, puts you in real conversation (Papo AI plus live classes), and tells you how ready you are for the exam.
   Evidence: game-not-teaching 39/4, grammar 27/3, speaking 54/6.
2. For people who quit because of energy and ads, Papo lets you learn as much as you want with no hearts and no ads in the paid plan.
   Evidence: energy 25/6, ads 23/5.
3. For people stuck at beginner, Papo takes you from A1 to B1 with conversation and real exams.
   Evidence: level 23/5 (exam requests are thin).
