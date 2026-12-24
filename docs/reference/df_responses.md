# Young People Survey Responses

Survey responses from 1010 young people (15-30 years old) on music
preferences, movie preferences, hobbies, phobias, health habits,
personality traits, spending habits, and demographics.

## Usage

``` r
df_responses
```

## Format

A data frame with 1010 rows and 151 variables. Most items are rated from
1 to 5: the music and movie genres (Dance to Opera, Horror to Action)
from 1 (don't enjoy at all) to 5 (enjoy very much); the hobbies and
interests (History to Pets) from 1 (not interested) to 5 (very
interested); the phobias (Flying to Fear of public speaking) from 1 (not
afraid at all) to 5 (very afraid of); Slow songs or fast songs from 1
(slow paced music) to 5 (fast paced music); and Music, Movies and the
items from Healthy eating to Spending on healthy eating from 1 (strongly
disagree) to 5 (strongly agree). Eleven columns hold text answers
(listed with their values below); in these an empty string ("") marks a
missing answer. The numeric columns use NA for a missing answer.

- **Participant Number**: Unique participant identifier: the row number,
  added by researchpy (not in the original data)

- **Music**: Interest in music generally

- **Slow songs or fast songs**: Preference for slow vs fast songs

- **Dance**: Interest in dance music

- **Folk**: Interest in folk music

- **Country**: Interest in country music

- **Classical music**: Interest in classical music

- **Musical**: Interest in musicals

- **Pop**: Interest in pop music

- **Rock**: Interest in rock music

- **Metal or Hardrock**: Interest in metal / hardrock

- **Punk**: Interest in punk music

- **Hiphop, Rap**: Interest in hiphop / rap

- **Reggae, Ska**: Interest in reggae / ska

- **Swing, Jazz**: Interest in swing / jazz

- **Rock n roll**: Interest in rock n roll

- **Alternative**: Interest in alternative music

- **Latino**: Interest in Latino music

- **Techno, Trance**: Interest in techno / trance

- **Opera**: Interest in opera

- **Movies**: Interest in movies generally

- **Horror**: Interest in horror films

- **Thriller**: Interest in thrillers

- **Comedy**: Interest in comedy films

- **Romantic**: Interest in romantic films

- **Sci-fi**: Interest in sci-fi films

- **War**: Interest in war films

- **Fantasy/Fairy tales**: Interest in fantasy films

- **Animated**: Interest in animated films

- **Documentary**: Interest in documentaries

- **Western**: Interest in westerns

- **Action**: Interest in action films

- **History**: Interest in history

- **Psychology**: Interest in psychology

- **Politics**: Interest in politics

- **Mathematics**: Interest in mathematics

- **Physics**: Interest in physics

- **Internet**: Interest in internet

- **PC**: Interest in computers

- **Economy Management**: Interest in economy / management

- **Biology**: Interest in biology

- **Chemistry**: Interest in chemistry

- **Reading**: Interest in poetry reading

- **Geography**: Interest in geography

- **Foreign languages**: Interest in foreign languages

- **Medicine**: Interest in medicine

- **Law**: Interest in law

- **Cars**: Interest in cars

- **Art exhibitions**: Interest in art

- **Religion**: Interest in religion

- **Countryside, outdoors**: Interest in countryside / outdoors

- **Dancing**: Interest in dancing

- **Musical instruments**: Interest in playing musical instruments

- **Writing**: Interest in poetry writing

- **Passive sport**: Interest in sport and leisure activities

- **Active sport**: Interest in sport at competitive level

- **Gardening**: Interest in gardening

- **Celebrities**: Interest in celebrities

- **Shopping**: Interest in shopping

- **Science and technology**: Interest in science and technology

- **Theatre**: Interest in theater

- **Fun with friends**: Enjoyment of socializing with friends

- **Adrenaline sports**: Interest in adrenaline sports

- **Pets**: Interest in pets

- **Flying**: Fear of flying

- **Storm**: Fear of storms

- **Darkness**: Fear of darkness

- **Heights**: Fear of heights

- **Spiders**: Fear of spiders

- **Snakes**: Fear of snakes

- **Rats**: Fear of rats

- **Ageing**: Fear of aging

- **Dangerous dogs**: Fear of dangerous dogs

- **Fear of public speaking**: Fear of public speaking

- **Smoking**: Smoking habits (text: "never smoked", "tried smoking",
  "former smoker", "current smoker")

- **Alcohol**: Alcohol consumption (text: "never", "social drinker",
  "drink a lot")

- **Healthy eating**: "I live a very healthy lifestyle."

- **Daily events**: "I take notice of what goes on around me."

- **Prioritising workload**: "I try to do tasks as soon as possible and
  not leave them until last minute."

- **Writing notes**: Habit of writing notes

- **Workaholism**: Tendency toward workaholism

- **Thinking ahead**: Tendency to think ahead

- **Final judgement**: "I believe that bad people will suffer one day
  and good people will be rewarded."

- **Reliability**: Self-rated reliability

- **Keeping promises**: Tendency to keep promises

- **Loss of interest**: "I can fall for someone very quickly and then
  completely lose interest."

- **Friends versus money**: Attitude toward friends vs money

- **Funniness**: "I always try to be the funniest one."

- **Fake**: Tendency to be fake

- **Criminal damage**: "I damaged things in the past when angry."

- **Decision making**: Decision-making style

- **Elections**: Attitude toward elections

- **Self-criticism**: Tendency toward self-criticism

- **Judgment calls**: "I can tell if people listen to me or not when I
  talk to them."

- **Hypochondria**: Tendency toward hypochondria

- **Empathy**: Level of empathy

- **Eating to survive**: Attitude toward eating

- **Giving**: Tendency to give to others

- **Compassion to animals**: Compassion toward animals

- **Borrowed stuff**: "I look after things I have borrowed from others."

- **Loneliness**: Tendency to feel lonely

- **Cheating in school**: "I used to cheat at school."

- **Health**: "I worry about my health."

- **Changing the past**: Desire to change the past

- **God**: Belief in God

- **Dreams**: "I always have good dreams."

- **Charity**: Attitude toward charity

- **Number of friends**: "I have lots of friends."

- **Punctuality**: Self-rated punctuality (text: "i am often early", "i
  am always on time", "i am often running late")

- **Lying**: Tendency to lie (text: "never", "sometimes", "only to avoid
  hurting someone", "everytime it suits me")

- **Waiting**: Attitude toward waiting

- **New environment**: Comfort in new environments

- **Mood swings**: Tendency to have mood swings

- **Appearence and gestures**: Attention to appearance and gestures

- **Socializing**: Enjoyment of socializing

- **Achievements**: "I always let other people know about my
  achievements."

- **Responding to a serious letter**: "I think carefully before
  answering any important letters."

- **Children**: Attitude toward children

- **Assertiveness**: Level of assertiveness

- **Getting angry**: Tendency to get angry

- **Knowing the right people**: Value placed on knowing the right people

- **Public speaking**: "I have to be well prepared before public
  speaking."

- **Unpopularity**: Attitude toward unpopularity

- **Life struggles**: "I cry when I feel down or things don't go the
  right way."

- **Happiness in life**: Self-rated happiness

- **Energy levels**: Self-rated energy levels

- **Small - big dogs**: "I prefer big dangerous dogs to smaller, calmer
  dogs."

- **Personality**: "I believe all my personality traits are positive."

- **Finding lost valuables**: Tendency to return lost valuables

- **Getting up**: "I find it very difficult to get up in the morning."

- **Interests or hobbies**: "I have many different hobbies and
  interests."

- **Parents' advice**: Attitude toward parents' advice

- **Questionnaires or polls**: Attitude toward questionnaires

- **Internet usage**: Time spent on the internet (text: "no time at
  all", "less than an hour a day", "few hours a day", "most of the day")

- **Finances**: "I save all the money I can."

- **Shopping centres**: Attitude toward shopping centers

- **Branded clothing**: Attitude toward branded clothing

- **Entertainment spending**: Spending on entertainment

- **Spending on looks**: Spending on looks

- **Spending on gadgets**: Spending on gadgets

- **Spending on healthy eating**: Spending on healthy eating

- **Age**: Age in years

- **Height**: Height in cm (one value of 62, also in the original data,
  looks like an error)

- **Weight**: Weight in kg

- **Number of siblings**: Number of siblings

- **Gender**: text: "female", "male"

- **Left - right handed**: text: "right handed", "left handed"

- **Education**: text: "currently a primary school pupil", "primary
  school", "secondary school", "college/bachelor degree", "masters
  degree", "doctorate degree"

- **Only child**: text: "yes", "no"

- **Village - town**: text: "village", "city"

- **House - block of flats**: text: "house/bungalow", "block of flats"

## Source

Sabo, M. (2016). Young People Survey \[Data set\]. Kaggle.
<https://www.kaggle.com/datasets/miroslavsabo/young-people-survey>. In
2013, students of Statistics at FSEV UK (Comenius University in
Bratislava) asked their friends, Slovaks aged 15-30, to take part; the
questionnaire was in Slovak and was later translated into English.
License: CC0 1.0. rwf downloaded it from Corey Bryant's [Data-sets
repository](https://github.com/Corey-Bryant/Data-sets) (researchpy),
which added Participant Number.

## Examples

``` r
data(df_responses)
head(df_responses)
#>   Participant Number Music Slow songs or fast songs Dance Folk Country Classical music Musical Pop Rock Metal or Hardrock Punk Hiphop, Rap Reggae, Ska Swing, Jazz Rock n roll Alternative Latino
#> 1                  1     5                        3     2    1       2               2       1   5    5                 1    1           1           1           1           3           1      1
#> 2                  2     4                        4     2    1       1               1       2   3    5                 4    4           1           3           1           4           4      2
#> 3                  3     5                        5     2    2       3               4       5   3    5                 3    4           1           4           3           5           5      5
#> 4                  4     5                        3     2    1       1               1       1   2    2                 1    4           2           2           1           2           5      1
#> 5                  5     5                        3     4    3       2               4       3   5    3                 1    2           5           3           2           1           2      4
#> 6                  6     5                        3     2    3       2               3       3   2    5                 5    3           4           3           4           4           5      3
#>   Techno, Trance Opera Movies Horror Thriller Comedy Romantic Sci-fi War Fantasy/Fairy tales Animated Documentary Western Action History Psychology Politics Mathematics Physics Internet PC
#> 1              1     1      5      4        2      5        4      4   1                   5        5           3       1      2       1          5        1           3       3        5  3
#> 2              1     1      5      2        2      4        3      4   1                   3        5           4       1      4       1          3        4           5       2        4  4
#> 3              1     3      5      3        4      4        2      4   2                   5        5           2       2      1       1          2        1           5       2        4  2
#> 4              2     1      5      4        4      3        3      4   3                   1        2           5       1      2       4          4        5           4       1        3  1
#> 5              2     2      5      4        4      5        2      3   3                   4        4           3       1      4       3          2        3           2       2        2  2
#> 6              1     3      5      5        5      5        2      3   3                   4        3           3       2      4       5          3        4           2       3        4  4
#>   Economy Management Biology Chemistry Reading Geography Foreign languages Medicine Law Cars Art exhibitions Religion Countryside, outdoors Dancing Musical instruments Writing Passive sport
#> 1                  5       3         3       3         3                 5        3   1    1               1        1                     5       3                   3       2             1
#> 2                  5       1         1       4         4                 5        1   2    2               2        1                     1       1                   1       1             1
#> 3                  4       1         1       5         2                 5        2   3    1               5        5                     5       5                   5       5             5
#> 4                  2       3         3       5         4                 4        2   5    1               5        4                     1       1                   1       3             1
#> 5                  2       3         3       5         2                 3        3   2    3               1        4                     4       1                   3       1             3
#> 6                  1       4         4       3         3                 4        4   3    5               2        2                     5       1                   5       1             5
#>   Active sport Gardening Celebrities Shopping Science and technology Theatre Fun with friends Adrenaline sports Pets Flying Storm Darkness Heights Spiders Snakes Rats Ageing Dangerous dogs
#> 1            5         5           1        4                      4       2                5                 4    4      1     1        1       1       1      5    3      1              3
#> 2            1         1           2        3                      3       2                4                 2    5      1     1        1       2       1      1    1      3              1
#> 3            2         1           1        4                      2       5                5                 5    5      1     1        1       1       1      1    1      1              1
#> 4            1         1           2        4                      3       1                2                 1    1      2     1        1       3       5      5    5      4              5
#> 5            1         4           3        3                      3       2                4                 2    1      1     2        1       1       1      1    2      2              4
#> 6            4         2           1        2                      3       1                3                 3    2      3     2        2       2       1      2    2      1              1
#>   Fear of public speaking       Smoking        Alcohol Healthy eating Daily events Prioritising workload Writing notes Workaholism Thinking ahead Final judgement Reliability Keeping promises
#> 1                       2  never smoked    drink a lot              4            2                     2             5           4              2               5           4                4
#> 2                       4  never smoked    drink a lot              3            3                     2             4           5              4               1           4                4
#> 3                       2 tried smoking    drink a lot              3            1                     2             5           3              5               3           4                5
#> 4                       5 former smoker    drink a lot              3            4                     4             4           5              3               1           3                4
#> 5                       3 tried smoking social drinker              4            3                     1             2           3              5               5           5                4
#> 6                       3  never smoked          never              2            2                     2             3           3              3               1           3                4
#>   Loss of interest Friends versus money Funniness Fake Criminal damage Decision making Elections Self-criticism Judgment calls Hypochondria Empathy Eating to survive Giving Compassion to animals
#> 1                1                    3         5    1               1               3         4              1              3            1       3                 1      4                     5
#> 2                3                    4         3    2               1               2         5              4              4            1       2                 1      2                     4
#> 3                1                    5         2    4               1               3         5              4              4            1       5                 5      5                     4
#> 4                5                    2         1    1               5               5         5              5              4            3       3                 1      1                     2
#> 5                2                    3         3    2               1               3         5              5              5            1       3                 1      3                     3
#> 6                3                    2         3    1               4               2         5              4              4            1       4                 2      3                     5
#>   Borrowed stuff Loneliness Cheating in school Health Changing the past God Dreams Charity Number of friends             Punctuality                         Lying Waiting New environment Mood swings
#> 1              4          3                  2      1                 1   1      4       2                 3     i am always on time                         never       3               4           3
#> 2              3          2                  4      4                 4   1      3       1                 3        i am often early                     sometimes       3               4           4
#> 3              2          5                  3      2                 5   5      1       3                 3 i am often running late                     sometimes       2               3           4
#> 4              5          5                  5      1                 5   4      3       3                 1        i am often early only to avoid hurting someone       1               1           5
#> 5              4          3                  5      3                 4   5      3       3                 3     i am always on time         everytime it suits me       3               4           2
#> 6              5          2                  4      3                 3   3      3       2                 3        i am often early only to avoid hurting someone       3               4           3
#>   Appearence and gestures Socializing Achievements Responding to a serious letter Children Assertiveness Getting angry Knowing the right people Public speaking Unpopularity Life struggles
#> 1                       4           3            4                              3        5             1             1                        3               5            5              1
#> 2                       4           4            2                              4        2             2             5                        4               4            4              1
#> 3                       3           5            3                              4        4             3             4                        3               2            4              4
#> 4                       3           1            3                              3        2             5             5                        4               5            3              3
#> 5                       3           3            3                              3        5             4             2                        3               5            5              2
#> 6                       3           4            2                              2        3             4             3                        4               4            4              3
#>   Happiness in life Energy levels Small - big dogs Personality Finding lost valuables Getting up Interests or hobbies Parents' advice Questionnaires or polls  Internet usage Finances Shopping centres
#> 1                 4             5                1           4                      3          2                    3               4                       3 few hours a day        3                4
#> 2                 4             3                5           3                      4          5                    3               2                       3 few hours a day        3                4
#> 3                 4             4                3           3                      3          4                    5               3                       1 few hours a day        2                4
#> 4                 2             2                1           2                      1          1                   NA               2                       4 most of the day        2                4
#> 5                 3             5                3           3                      2          4                    3               3                       3 few hours a day        4                3
#> 6                 3             4                4           3                      3          3                    5               3                       4 few hours a day        2                3
#>   Branded clothing Entertainment spending Spending on looks Spending on gadgets Spending on healthy eating Age Height Weight Number of siblings Gender Left - right handed               Education
#> 1                5                      3                 3                   1                          3  20    163     48                  1 female        right handed college/bachelor degree
#> 2                1                      4                 2                   5                          2  19    163     58                  2 female        right handed college/bachelor degree
#> 3                1                      4                 3                   4                          2  20    176     67                  2 female        right handed        secondary school
#> 4                3                      3                 4                   4                          1  22    172     59                  1 female        right handed college/bachelor degree
#> 5                4                      3                 3                   2                          4  20    170     59                  1 female        right handed        secondary school
#> 6                3                      3                 1                   4                          4  20    186     77                  1   male        right handed        secondary school
#>   Only child Village - town House - block of flats
#> 1         no        village         block of flats
#> 2         no           city         block of flats
#> 3         no           city         block of flats
#> 4        yes           city         house/bungalow
#> 5         no        village         house/bungalow
#> 6         no           city         block of flats
```
