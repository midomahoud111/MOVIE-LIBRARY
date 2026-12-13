-- =====================================================
-- EGYWORSE - Complete Database Schema (Movies + Series)
-- =====================================================
SET NAMES utf8mb4;                                     -- Ensure full UTF-8 support (accents, special characters, emojis)

-- Drop child tables first (tables with FOREIGN KEYs) before parent tables to avoid constraint errors
DROP TABLE IF EXISTS series_watchlist;                 -- Bridge table linking users <-> saved series
DROP TABLE IF EXISTS series_ratings;                   -- Bridge table linking users <-> series scores
DROP TABLE IF EXISTS series;                           -- Parent table storing TV series metadata
DROP TABLE IF EXISTS watchlist;                        -- Bridge table linking users <-> saved movies
DROP TABLE IF EXISTS ratings;                          -- Bridge table linking users <-> movie scores
DROP TABLE IF EXISTS movies;                           -- Parent table storing movie metadata
DROP TABLE IF EXISTS users;                            -- Parent table storing user accounts

-- 1. USERS TABLE: Stores registered accounts
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique numeric user identifier
  username VARCHAR(50) NOT NULL UNIQUE,                -- Display name; UNIQUE prevents duplicate usernames
  email VARCHAR(100) NOT NULL UNIQUE,                  -- Login identifier; UNIQUE prevents duplicate emails
  password_hash VARCHAR(255) NOT NULL,                 -- Stores password_hash() output (never plain-text passwords)
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP       -- Automatically records account creation date/time
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;               -- InnoDB engine is required to enforce FOREIGN KEY constraints

-- 2. MOVIES TABLE: Stores the 100 catalog films
CREATE TABLE movies (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique numeric movie identifier
  title VARCHAR(150) NOT NULL,                         -- Movie title
  release_year SMALLINT NOT NULL,                      -- 4-digit release year
  director VARCHAR(100),                               -- Director name(s)
  cast_main VARCHAR(255),                              -- Lead actors comma-separated
  genre VARCHAR(30) NOT NULL,                          -- Primary genre used for filtering/grouping
  summary TEXT,                                        -- Plot synopsis
  poster VARCHAR(150),                                 -- Filename inside images/posters/ (e.g., movie-1.svg)
  imdb_rating DECIMAL(3,1),                            -- Fallback rating (e.g., 8.5) shown when community votes = 0
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP       -- Record insertion timestamp
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. MOVIE RATINGS TABLE: Many-to-many relationship between users and movies with a score
CREATE TABLE ratings (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique rating row ID
  user_id INT NOT NULL,                                -- References users.id
  movie_id INT NOT NULL,                               -- References movies.id
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 10), -- Enforces valid 1–10 score at the database level
  UNIQUE (user_id, movie_id),                          -- Composite unique key: 1 user can rate each movie only once
  FOREIGN KEY (user_id) REFERENCES users(id),          -- Prevents orphan ratings for non-existent users
  FOREIGN KEY (movie_id) REFERENCES movies(id)         -- Prevents rating a non-existent movie
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. MOVIE WATCHLIST TABLE: Many-to-many saved list between users and movies
CREATE TABLE watchlist (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique watchlist entry ID
  user_id INT NOT NULL,                                -- References users.id
  movie_id INT NOT NULL,                               -- References movies.id
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,        -- Used to sort watchlist newest-added first
  UNIQUE (user_id, movie_id),                          -- Prevents saving the same movie twice for the same user
  FOREIGN KEY (user_id) REFERENCES users(id),          -- Links to users table
  FOREIGN KEY (movie_id) REFERENCES movies(id)         -- Links to movies table
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. SERIES TABLE [NEW]: Stores the 50 catalog TV series
CREATE TABLE series (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique numeric series identifier
  title VARCHAR(150) NOT NULL,                         -- Series title
  release_year SMALLINT NOT NULL,                      -- First-air release year
  seasons SMALLINT UNSIGNED NOT NULL,                  -- Total number of seasons (unsigned = non-negative)
  episodes SMALLINT UNSIGNED NOT NULL,                 -- Total number of episodes across all seasons
  creator VARCHAR(100),                                -- Showrunner / creator name(s)
  cast_main VARCHAR(255),                              -- Main cast comma-separated
  genre VARCHAR(30) NOT NULL,                          -- Primary genre for filtering
  summary TEXT,                                        -- Series synopsis
  poster VARCHAR(150),                                 -- Poster filename (e.g., series-1.svg)
  imdb_rating DECIMAL(3,1),                            -- Fallback rating shown when community votes = 0
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP       -- Record insertion timestamp
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. SERIES RATINGS TABLE [NEW]: Stores 1–10 user ratings for TV series
CREATE TABLE series_ratings (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique series rating row ID
  user_id INT NOT NULL,                                -- References users.id
  series_id INT NOT NULL,                              -- References series.id
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 10), -- Enforces 1–10 score range
  UNIQUE (user_id, series_id),                         -- Enables ON DUPLICATE KEY UPDATE in rate_series.php
  FOREIGN KEY (user_id) REFERENCES users(id),          -- Links to users table
  FOREIGN KEY (series_id) REFERENCES series(id)        -- Links to series table
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. SERIES WATCHLIST TABLE [NEW]: Stores saved TV series per user
CREATE TABLE series_watchlist (
  id INT AUTO_INCREMENT PRIMARY KEY,                   -- Unique series watchlist entry ID
  user_id INT NOT NULL,                                -- References users.id
  series_id INT NOT NULL,                              -- References series.id
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,        -- Timestamp when user added the series
  UNIQUE (user_id, series_id),                         -- Enables INSERT IGNORE in series_watchlist_toggle.php
  FOREIGN KEY (user_id) REFERENCES users(id),          -- Links to users table
  FOREIGN KEY (series_id) REFERENCES series(id)        -- Links to series table
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Followed by INSERT INTO movies (...) [100 rows] and INSERT INTO series (...) [50 rows]

INSERT INTO movies (title, release_year, director, cast_main, genre, summary, poster, imdb_rating) VALUES
('Dune: Part Two',2024,'Denis Villeneuve','Timothée Chalamet, Zendaya','Sci-Fi','Paul Atreides joins the Fremen on the desert planet Arrakis and rises as a leader among them while seeking revenge on the conspirators who destroyed his family. As the war for the planet grows and he falls for Chani, he must choose between his love and the terrible future he has foreseen.','movie-1.svg',8.5),
('Spider-Man: Into the Spider-Verse',2018,'Bob Persichetti, Peter Ramsey, Rodney Rothman','Shameik Moore, Jake Johnson','Animation','Teenager Miles Morales becomes Spider-Man in Brooklyn after Peter Parker is gone, then meets other Spider-heroes from different dimensions who were pulled into his world. Together they must stop a villain who is tearing reality apart, while Miles learns to trust himself.','movie-2.svg',8.4),
('Spider-Man: Across the Spider-Verse',2023,'Joaquim Dos Santos, Kemp Powers, Justin K. Thompson','Shameik Moore, Hailee Steinfeld','Animation','Miles Morales is pulled across the multiverse and meets a huge team of Spider-People who protect its balance. When he clashes with them over how to save the people he loves, he has to decide what kind of hero he wants to be.','movie-3.svg',8.4),
('Oppenheimer',2023,'Christopher Nolan','Cillian Murphy, Emily Blunt','Drama','The story of J. Robert Oppenheimer, the physicist who leads the secret wartime effort to build the first atomic bomb. Years later, his triumph is overshadowed by moral doubt and a bitter political fight over his loyalty and his legacy.','movie-4.svg',8.3),
('The Wild Robot',2024,'Chris Sanders','Lupita Nyong''o, Pedro Pascal','Animation','A service robot washes up on a remote island with no instructions and no one to serve. Slowly she learns the language of the animals, adopts an orphaned gosling, and discovers what it means to belong to a family and a place.','movie-5.svg',8.2),
('Inside Out',2015,'Pete Docter','Amy Poehler, Phyllis Smith','Animation','When eleven-year-old Riley moves to a new city, the emotions in her mind (Joy, Sadness, Anger, Fear and Disgust) struggle to help her cope. After Joy and Sadness get lost far from headquarters, they must find their way back before Riley loses herself.','movie-6.svg',8.1),
('Mad Max: Fury Road',2015,'George Miller','Tom Hardy, Charlize Theron','Action','In a desert wasteland ruled by a tyrant warlord, the rebel driver Furiosa escapes with his prized captives, and the drifter Max is dragged into the fight. What follows is one relentless chase across the desert where survival depends on trust.','movie-7.svg',8.1),
('Dune',2021,'Denis Villeneuve','Timothée Chalamet, Rebecca Ferguson','Sci-Fi','Paul Atreides, the heir of a noble family, travels with his parents to the desert planet Arrakis, the only source of the most valuable substance in the universe. When betrayal tears his family apart, he is forced to flee into the desert and find his place among its people.','movie-8.svg',8.0),
('The Holdovers',2023,'Alexander Payne','Paul Giamatti, Da''Vine Joy Randolph','Drama','In 1970, a strict and unpopular teacher at a New England boarding school is stuck supervising the students who have nowhere to go over the Christmas break. Together with the grieving school cook, they form an unexpected bond that changes each of them.','movie-9.svg',7.9),
('Past Lives',2023,'Celine Song','Greta Lee, Teo Yoo','Romance','Two childhood friends in Seoul drift apart when one family emigrates, then reconnect online and finally meet in New York decades later. A quiet and tender look at love, memory and the paths we never took.','movie-10.svg',7.8),
('Poor Things',2023,'Yorgos Lanthimos','Emma Stone, Mark Ruffalo','Comedy','A young woman brought back to life by an eccentric scientist sets out on a wild journey across Europe with a charming lawyer. As she gains independence and new ideas about the world, she refuses to live by anyone else''s rules.','movie-11.svg',7.8),
('Godzilla Minus One',2023,'Takashi Yamazaki','Ryunosuke Kamiki, Minami Hamabe','Action','In post-war Japan, a failed kamikaze pilot haunted by guilt tries to rebuild his life among the ruins of Tokyo. When a monstrous creature rises from the sea, he and a group of ordinary survivors must face it with almost no help.','movie-12.svg',7.7),
('Mad Max 2: The Road Warrior',1981,'George Miller','Mel Gibson, Bruce Spence','Action','In a wasteland after the collapse of civilization, the drifter Max reluctantly helps a small group of settlers who guard a precious fuel refinery. Hordes of raiders surround them, and the only way out is a daring escape across the desert.','movie-13.svg',7.6),
('Anatomy of a Fall',2023,'Justine Triet','Sandra Hüller, Swann Arlaud','Thriller','A famous writer is accused of murder after her husband is found dead in the snow outside their mountain home. The trial turns into a painful dissection of their marriage, with their visually impaired son as the key witness.','movie-14.svg',7.6),
('Inside Out 2',2024,'Kelsey Mann','Amy Poehler, Maya Hawke','Animation','Riley is now a teenager, and a new set of emotions led by Anxiety crashes into headquarters and pushes Joy and the others aside. As the pressure of a hockey camp builds, she has to figure out who she really wants to be.','movie-15.svg',7.6),
('Anora',2024,'Sean Baker','Mikey Madison, Mark Eydelshteyn','Comedy','A young sex worker from Brooklyn impulsively marries the son of a Russian oligarch in Las Vegas. When his family hears the news, their men arrive to get the marriage annulled, and one chaotic night spirals out of control.','movie-16.svg',7.5),
('Furiosa: A Mad Max Saga',2024,'George Miller','Anya Taylor-Joy, Chris Hemsworth','Action','Taken from the Green Place as a child, Furiosa grows up in a wasteland ruled by warlords. Years before the events of Fury Road, she plots a way back home while a ruthless tyrant and his rivals fight for control of the desert.','movie-17.svg',7.5),
('Sinners',2025,'Ryan Coogler','Michael B. Jordan, Hailee Steinfeld','Horror','Twin brothers return to their Mississippi hometown in the 1930s to open a juke joint, hoping to leave their troubled pasts behind. On opening night, something sinister is drawn to the music and the crowd.','movie-18.svg',7.5),
('Conclave',2024,'Edward Berger','Ralph Fiennes, Stanley Tucci','Thriller','After the pope dies unexpectedly, a cardinal must organize the secret election of his successor. As rival factions maneuver and hidden secrets come to light, he begins to doubt the men he trusts and even his own faith.','movie-19.svg',7.4),
('The Zone of Interest',2023,'Jonathan Glazer','Christian Friedel, Sandra Hüller','Drama','A Nazi commandant and his wife raise their family in a pleasant house and garden right beside the walls of Auschwitz. The film never shows the camp itself, only the ordinary routines of their life and the disturbing sounds from the other side of the wall.','movie-20.svg',7.3),
('The Substance',2024,'Coralie Fargeat','Demi Moore, Margaret Qualley','Horror','An aging TV fitness star who is pushed out of her own show takes a mysterious drug that creates a younger, perfect version of herself. The two must share one life and follow strict rules, but the balance soon begins to break down.','movie-21.svg',7.2),
('Challengers',2024,'Luca Guadagnino','Zendaya, Mike Faist','Romance','A former tennis prodigy turned coach pushes her husband through a comeback, and he ends up facing his old best friend, who was once her lover. Across one tense match, flashbacks reveal how the three of them became so tangled up.','movie-22.svg',7.2),
('Barbie',2023,'Greta Gerwig','Margot Robbie, Ryan Gosling','Comedy','Barbie lives in the perfect world of Barbieland until she starts having thoughts about death and flaws. She travels to the real world with Ken to find out why, and discovers it is far more complicated than she ever imagined.','movie-23.svg',6.8),
('Mad Max',1979,'George Miller','Mel Gibson, Joanne Samuel','Action','In a near future where law and order are breaking down, a highway patrolman named Max faces a violent motorcycle gang. After they harm the people he loves, he turns into a relentless avenger on the empty roads.','movie-24.svg',6.8),
('The Creator',2023,'Gareth Edwards','John David Washington, Gemma Chan','Sci-Fi','In a future war between humans and artificial intelligence, a former soldier is hired to find and destroy the weapon that could end the conflict. He discovers it takes the shape of a child, which forces him to question which side he is really on.','movie-25.svg',6.7),
('Nosferatu',2024,'Robert Eggers','Lily-Rose Depp, Bill Skarsgård','Horror','A young woman in 19th-century Germany is haunted by dark visions and by an ancient vampire who becomes obsessed with her. When he descends on her town, her husband and a group of scholars race to stop the plague he brings with him.','movie-26.svg',6.6),
('Mad Max Beyond Thunderdome',1985,'George Miller, George Ogilvie','Mel Gibson, Tina Turner','Action','Max is cheated out of his belongings and finds himself in Bartertown, a lawless trading city ruled by a ruthless queen. After a deadly arena fight, he ends up leading a tribe of lost children who dream of a better place.','movie-27.svg',6.2),
('The Godfather', 1972, 'Francis Ford Coppola', 'Marlon Brando, Al Pacino, James Caan', 'Drama', 'The aging patriarch of an organized crime dynasty transfers control of his clandestine empire to his reluctant youngest son.', 'movie-28.svg', 9.2),
('The Godfather Part II', 1974, 'Francis Ford Coppola', 'Al Pacino, Robert De Niro, Robert Duvall', 'Drama', 'The early life and career of Vito Corleone in 1920s New York is portrayed while his son Michael expands and tightens his grip on the family crime syndicate.', 'movie-29.svg', 9.0),
('The Godfather Part III', 1990, 'Francis Ford Coppola', 'Al Pacino, Diane Keaton, Andy Garcia', 'Drama', 'In the midst of trying to legitimize his business dealings in 1979 New York and Italy, an aging Michael Corleone seeks a suitable successor while confronting past sins.', 'movie-30.svg', 7.6),
('Scarface', 1983, 'Brian De Palma', 'Al Pacino, Michelle Pfeiffer, Steven Bauer', 'Action', 'In 1980 Miami, a determined Cuban immigrant takes over a drug cartel and succumbs to greed, paranoia, and violence.', 'movie-31.svg', 8.3),
('Carlito''s Way', 1993, 'Brian De Palma', 'Al Pacino, Sean Penn, Penelope Ann Miller', 'Thriller', 'A Puerto Rican former convict released from prison pledges to stay straight and leave New York, only to be pulled back into the criminal underworld.', 'movie-32.svg', 7.9),
('Dog Day Afternoon', 1975, 'Sidney Lumet', 'Al Pacino, John Cazale, Charles Durning', 'Drama', 'Three amateur criminals rob a Brooklyn bank, only for a simple heist to spiral into a tense media-hyped hostage standoff.', 'movie-33.svg', 8.0),
('Serpico', 1973, 'Sidney Lumet', 'Al Pacino, John Randolph, Jack Kehoe', 'Drama', 'An honest New York City cop blows the whistle on entrenched department-wide corruption and faces isolation and danger from fellow officers.', 'movie-34.svg', 7.7),
('Heat', 1995, 'Michael Mann', 'Al Pacino, Robert De Niro, Val Kilmer', 'Action', 'A master thief and a relentless LAPD detective locked on opposite sides of the law find themselves mirroring each other across Los Angeles.', 'movie-35.svg', 8.3),
('Casino', 1995, 'Martin Scorsese', 'Robert De Niro, Sharon Stone, Joe Pesci', 'Drama', 'In 1970s Las Vegas, a shrewd handicapper runs a mob-backed casino while a volatile enforcer and a complex hustler test every boundary.', 'movie-36.svg', 8.2),
('Insomnia', 2002, 'Christopher Nolan', 'Al Pacino, Robin Williams, Hilary Swank', 'Thriller', 'A sleep-deprived detective investigating a murder in an Alaskan town where the sun never sets enters a psychological cat-and-mouse game with the prime suspect.', 'movie-37.svg', 7.2),
('Blade Runner', 1982, 'Ridley Scott', 'Harrison Ford, Rutger Hauer, Sean Young', 'Sci-Fi', 'In a rain-soaked futuristic Los Angeles, a weary blade runner is tasked with hunting down four escaped bioengineered replicants.', 'movie-38.svg', 8.1),
('Blade Runner 2049', 2017, 'Denis Villeneuve', 'Ryan Gosling, Harrison Ford, Ana de Armas', 'Sci-Fi', 'A young blade runner''s discovery of a long-buried secret leads him to track down former blade runner Rick Deckard, who has been missing for thirty years.', 'movie-39.svg', 8.0),
('Inception', 2010, 'Christopher Nolan', 'Leonardo DiCaprio, Joseph Gordon-Levitt, Elliot Page', 'Sci-Fi', 'A skilled thief who steals secrets through dream-sharing technology is offered a chance to have his criminal history erased if he can plant an idea into a target''s mind.', 'movie-40.svg', 8.8),
('Batman Begins', 2005, 'Christopher Nolan', 'Christian Bale, Michael Caine, Liam Neeson', 'Action', 'After training with the League of Shadows, Bruce Wayne returns to Gotham City to fight crime and corruption as the vigilante Batman.', 'movie-41.svg', 8.2),
('The Dark Knight', 2008, 'Christopher Nolan', 'Christian Bale, Heath Ledger, Aaron Eckhart', 'Action', 'Batman, Lieutenant Gordon, and District Attorney Harvey Dent form an alliance to dismantle Gotham''s organized crime, only to be tested by the anarchic Joker.', 'movie-42.svg', 9.0),
('The Dark Knight Rises', 2012, 'Christopher Nolan', 'Christian Bale, Tom Hardy, Anne Hathaway', 'Action', 'Eight years after taking the fall for Harvey Dent''s crimes, a reclusive Bruce Wayne returns as Batman when the ruthless Bane threatens to destroy Gotham.', 'movie-43.svg', 8.4),
('The Batman', 2022, 'Matt Reeves', 'Robert Pattinson, Zoe Kravitz, Paul Dano', 'Action', 'In his second year fighting crime in a corrupt Gotham City, Batman uncovers a trail of riddles and family secrets leading to the Riddler.', 'movie-44.svg', 7.8),
('Spider-Man: Homecoming', 2017, 'Jon Watts', 'Tom Holland, Michael Keaton, Robert Downey Jr.', 'Action', 'Eager to prove himself as a full-fledged Avenger under Tony Stark''s watch, young Peter Parker confronts the Vulture and his high-tech black-market weapons.', 'movie-45.svg', 7.4),
('Spider-Man: Far From Home', 2019, 'Jon Watts', 'Tom Holland, Samuel L. Jackson, Jake Gyllenhaal', 'Action', 'During a school trip across Europe, Peter Parker is recruited by Nick Fury to team up with Mysterio against elemental threats.', 'movie-46.svg', 7.4),
('Spider-Man: No Way Home', 2021, 'Jon Watts', 'Tom Holland, Zendaya, Benedict Cumberbatch', 'Action', 'With his secret identity exposed, Peter Parker asks Doctor Strange for help, accidentally tearing open the multiverse and bringing villains from other worlds into his own.', 'movie-47.svg', 8.2),
('Spider-Man: Brand New Day', 2026, 'Destin Daniel Cretton', 'Tom Holland, Zendaya, Sadie Sink', 'Action', 'Anonymous and living in the wake of his world-altering sacrifice, Peter Parker faces street-level dangers, evolving powers, and fierce new threats in New York.', 'movie-48.svg', 8.1),
('Shutter Island', 2010, 'Martin Scorsese', 'Leonardo DiCaprio, Mark Ruffalo, Ben Kingsley', 'Thriller', 'In 1954, a U.S. Marshal investigates the disappearance of a patient from a remote island psychiatric facility, uncovering unsettling truths about the island and himself.', 'movie-49.svg', 8.2),
('Superman', 2025, 'James Gunn', 'David Corenswet, Rachel Brosnahan, Nicholas Hoult', 'Action', 'A young Clark Kent balances his journalism career at the Daily Planet and his moral ideals as Superman in a world full of metahumans and rivals.', 'movie-50.svg', 7.4),
('Justice League: Doom', 2012, 'Lauren Montgomery', 'Kevin Conroy, Tim Daly, Nathan Fillion', 'Animation', 'Vandal Savage steals Batman''s contingency plans for neutralizing the Justice League and hires the Legion of Doom to execute them.', 'movie-51.svg', 7.4),
('Justice League: The Flashpoint Paradox', 2013, 'Jay Oliva', 'Justin Chambers, Kevin McKidd, Michael B. Jordan', 'Animation', 'When Barry Allen wakes up in a fractured alternate timeline without his speed powers, he must team up with unlikely allies to restore reality.', 'movie-52.svg', 8.0),
('Scent of a Woman', 1992, 'Martin Brest', 'Al Pacino, Chris O''Donnell, Gabrielle Anwar', 'Drama', 'A prep school student takes a weekend job assisting a cantankerous, blind retired Army lieutenant colonel in New York City.', 'movie-53.svg', 8.0),
('Her', 2013, 'Spike Jonze', 'Joaquin Phoenix, Scarlett Johansson, Amy Adams', 'Romance', 'In a near-future Los Angeles, a lonely writer develops an intimate relationship with an intuitive operating system designed to learn and evolve.', 'movie-54.svg', 8.0),
('Taxi Driver', 1976, 'Martin Scorsese', 'Robert De Niro, Jodie Foster, Cybill Shepherd', 'Drama', 'A lonely, insomniac Vietnam War veteran working late-night shifts as a cab driver in New York City spirals toward violent obsession.', 'movie-55.svg', 8.2),
('Goodfellas', 1990, 'Martin Scorsese', 'Ray Liotta, Robert De Niro, Joe Pesci', 'Drama', 'The rise and volatile fall of Henry Hill and his associates in the New York mob over three decades.', 'movie-56.svg', 8.7),
('Fight Club', 1999, 'David Fincher', 'Brad Pitt, Edward Norton, Helena Bonham Carter', 'Drama', 'An insomniac office worker and a charismatic soap maker form an underground fight club that spirals into a sweeping anti-establishment movement.', 'movie-57.svg', 8.8),
('Se7en', 1995, 'David Fincher', 'Morgan Freeman, Brad Pitt, Kevin Spacey', 'Thriller', 'A veteran detective nearing retirement and his eager new partner hunt a methodical serial killer who uses the seven deadly sins as motifs.', 'movie-58.svg', 8.6),
('Toy Story', 1995, 'John Lasseter', 'Tom Hanks, Tim Allen, Don Rickles', 'Animation', 'A cowboy doll feels threatened and jealous when a modern spaceman action figure becomes his young owner''s new favorite toy.', 'movie-59.svg', 8.3),
('Toy Story 2', 1999, 'John Lasseter', 'Tom Hanks, Tim Allen, Joan Cusack', 'Animation', 'While Andy is away at camp, Woody is stolen by a toy collector, prompting Buzz and the gang to set off on a rescue mission.', 'movie-60.svg', 7.9),
('Toy Story 3', 2010, 'Lee Unkrich', 'Tom Hanks, Tim Allen, Joan Cusack', 'Animation', 'As Andy prepares to leave for college, Woody, Buzz, and their toy friends are mistakenly sent to a chaotic daycare center.', 'movie-61.svg', 8.3),
('Toy Story 4', 2019, 'Josh Cooley', 'Tom Hanks, Tim Allen, Annie Potts', 'Animation', 'Woody, Buzz, and Bonnie''s toys embark on a road trip where the arrival of a reluctant handmade toy named Forky leads to an unexpected reunion.', 'movie-62.svg', 7.7),
('Toy Story 5', 2026, 'Andrew Stanton', 'Tom Hanks, Tim Allen, Joan Cusack', 'Animation', 'Woody, Buzz, Jessie, and the toys face a new challenge as screen time and high-tech gadgets change how kids play.', 'movie-63.svg', 7.5),
('Once Upon a Time in Hollywood', 2019, 'Quentin Tarantino', 'Leonardo DiCaprio, Brad Pitt, Margot Robbie', 'Comedy', 'In 1969 Los Angeles, a fading TV actor and his longtime stunt double navigate a shifting Hollywood landscape.', 'movie-64.svg', 7.6),
('Oppenheimer', 2023, 'Christopher Nolan', 'Cillian Murphy, Emily Blunt, Matt Damon', 'Drama', 'The story of American scientist J. Robert Oppenheimer and his role in the Manhattan Project that developed the first nuclear weapons.', 'movie-65.svg', 8.3),
('The Odyssey', 2026, 'Christopher Nolan', 'Matt Damon, Tom Holland, Anne Hathaway', 'Action', 'Odysseus, king of Ithaca, embarks on a perilous ten-year journey home after the Trojan War across mythic seas and trials.', 'movie-66.svg', 8.4),
('Uncharted', 2022, 'Ruben Fleischer', 'Tom Holland, Mark Wahlberg, Antonio Banderas', 'Action', 'Street-smart Nathan Drake teams up with seasoned treasure hunter Victor "Sully" Sullivan to track down a fortune lost by Ferdinand Magellan.', 'movie-67.svg', 6.3),
('The Avengers', 2012, 'Joss Whedon', 'Robert Downey Jr., Chris Evans, Scarlett Johansson', 'Action', 'Earth''s mightiest heroes assemble for the first time when Loki threatens humanity with an alien army.', 'movie-68.svg', 8.0),
('Avengers: Age of Ultron', 2015, 'Joss Whedon', 'Robert Downey Jr., Chris Evans, Mark Ruffalo', 'Action', 'When Tony Stark''s peacekeeping program goes awry, the Avengers must stop a self-aware artificial intelligence named Ultron from wiping out humanity.', 'movie-69.svg', 7.3),
('Avengers: Infinity War', 2018, 'Anthony Russo, Joe Russo', 'Robert Downey Jr., Chris Hemsworth, Josh Brolin', 'Action', 'The Avengers and their allies risk everything to stop Thanos from collecting all six Infinity Stones and reshaping the universe.', 'movie-70.svg', 8.4),
('Avengers: Endgame', 2019, 'Anthony Russo, Joe Russo', 'Robert Downey Jr., Chris Evans, Mark Ruffalo', 'Action', 'After the devastating events of Infinity War, the surviving Avengers mount one last time-spanning mission to undo Thanos''s actions and restore order.', 'movie-71.svg', 8.4),
('Drive', 2011, 'Nicolas Winding Refn', 'Ryan Gosling, Carey Mulligan, Bryan Cranston', 'Thriller', 'A quiet Hollywood stunt driver who moonlights as a getaway driver finds his life unraveling after agreeing to help his neighbor''s husband.', 'movie-72.svg', 7.8),
('Project Hail Mary', 2026, 'Phil Lord, Christopher Miller', 'Ryan Gosling, Sandra Hüller, Ken Leung', 'Sci-Fi', 'A science teacher wakes up alone aboard a spaceship light-years from Earth with amnesia and must piece together how to save humanity from extinction.', 'movie-73.svg', 7.9),
('The Backrooms', 2026, 'Kane Parsons', 'Chiwetel Ejiofor, Renate Reinsve, Mark Duplass', 'Horror', 'Researchers and ordinary people confront a terrifying, shifting liminal dimension beyond reality that warps everything trapped inside.', 'movie-74.svg', 7.1),
('A Minecraft Movie', 2025, 'Jared Hess', 'Jason Momoa, Jack Black, Emma Myers', 'Comedy', 'Four misfits are pulled through a mysterious portal into the blocky Overworld, where they must team up with an eccentric crafter named Steve to survive.', 'movie-75.svg', 5.8),
('Prisoners', 2013, 'Denis Villeneuve', 'Hugh Jackman, Jake Gyllenhaal, Viola Davis', 'Thriller', 'When a father''s young daughter and her friend go missing, he takes matters into his own hands as a determined detective races against the clock.', 'movie-76.svg', 8.1),
('(500) Days of Summer', 2009, 'Marc Webb', 'Joseph Gordon-Levitt, Zooey Deschanel', 'Romance', 'A hopeless romantic greeting-card writer reflects on the 500 days of his unconventional relationship with a free-spirited coworker who does not believe in true love.', 'movie-77.svg', 7.7),
('John Wick', 2014, 'Chad Stahelski', 'Keanu Reeves, Michael Nyqvist, Alfie Allen', 'Action', 'An ex-hitman comes out of retirement to track down the gangsters that took everything from him, including a parting gift from his late wife.', 'movie-78.svg', 7.4),
('John Wick: Chapter 2', 2017, 'Chad Stahelski', 'Keanu Reeves, Riccardo Scamarcio, Ian McShane', 'Action', 'Forced back into the criminal underworld by a former associate''s blood oath, John Wick travels to Rome to face deadly assassins.', 'movie-79.svg', 7.4),
('John Wick: Chapter 3 - Parabellum', 2019, 'Chad Stahelski', 'Keanu Reeves, Halle Berry, Ian McShane', 'Action', 'Declared excommunicado with a massive bounty on his head, John Wick fights his way out of New York City with help from old allies.', 'movie-80.svg', 7.4),
('John Wick: Chapter 4', 2023, 'Chad Stahelski', 'Keanu Reeves, Donnie Yen, Bill Skarsgård', 'Action', 'John Wick uncovers a path to defeating the High Table, but must first face a powerful new adversary with global alliances and old friends turned foes.', 'movie-81.svg', 7.7),
('Justice League: War', 2014, 'Jay Oliva', 'Jason O''Mara, Alan Tudyk, Michelle Monaghan', 'Animation', 'As Darkseid''s forces invade Earth, suspicious heroes including Batman, Superman, Wonder Woman, Green Lantern, and The Flash clash before uniting as the Justice League.', 'movie-82.svg', 7.2),
('Batman: Under the Red Hood', 2010, 'Brandon Vietti', 'Bruce Greenwood, Jensen Ackles, John DiMaggio', 'Animation', 'A ruthless new vigilante calling himself the Red Hood wages war on Gotham''s crime syndicates, forcing Batman to confront painful ghosts from his past.', 'movie-83.svg', 8.0),
('The Karate Kid', 1984, 'John G. Avildsen', 'Ralph Macchio, Pat Morita, Elisabeth Shue', 'Drama', 'After moving to California and becoming the target of a cruel karate gang, a teenager is mentored in martial arts and life discipline by an unassuming handyman.', 'movie-84.svg', 7.3),
('Cast Away', 2000, 'Robert Zemeckis', 'Tom Hanks, Helen Hunt, Nick Searcy', 'Drama', 'After a plane crash leaves a FedEx systems engineer stranded alone on a remote South Pacific island for years, he fights for physical and emotional survival.', 'movie-85.svg', 7.8),
('A Clockwork Orange', 1971, 'Stanley Kubrick', 'Malcolm McDowell, Patrick Magee, Michael Bates', 'Sci-Fi', 'In a dystopian near-future Britain, a charismatic and violent delinquent undergoes an experimental aversion therapy designed to strip away his free will.', 'movie-86.svg', 8.2),
('El Camino: A Breaking Bad Movie', 2019, 'Vince Gilligan', 'Aaron Paul, Jesse Plemons, Robert Forster', 'Thriller', 'Fleeing captivity, police, and his own haunted past in the wake of Walter White''s downfall, Jesse Pinkman seeks a fresh start and a way to disappear.', 'movie-87.svg', 7.3),
('Interstellar', 2014, 'Christopher Nolan', 'Matthew McConaughey, Anne Hathaway, Jessica Chastain', 'Sci-Fi', 'With Earth facing ecological collapse, a team of astronauts travels through a wormhole near Saturn in search of a new habitable world for humanity.', 'movie-88.svg', 8.7),
('2001: A Space Odyssey', 1968, 'Stanley Kubrick', 'Keir Dullea, Gary Lockwood, Douglas Rain', 'Sci-Fi', 'A mysterious black monolith linked to human evolution leads astronauts on a deep-space mission to Jupiter alongside the sentient computer HAL 9000.', 'movie-89.svg', 8.3),
('K-19: The Widowmaker', 2002, 'Kathryn Bigelow', 'Harrison Ford, Liam Neeson, Peter Sarsgaard', 'Thriller', 'During the Cold War, a Soviet nuclear submarine suffers a catastrophic reactor coolant leak in the North Atlantic, forcing its captain and crew into a desperate race to prevent a nuclear disaster.', 'movie-90.svg', 6.7),
('The Irishman', 2019, 'Martin Scorsese', 'Robert De Niro, Al Pacino, Joe Pesci', 'Drama', 'A truck driver and World War II veteran recounts his decades-long rise as a hitman and union fixer tied to the Bufalino crime family and Jimmy Hoffa.', 'movie-91.svg', 7.8),
('Nightcrawler', 2014, 'Dan Gilroy', 'Jake Gyllenhaal, Rene Russo, Riz Ahmed', 'Thriller', 'Driven by ambition and devoid of moral limits, a petty thief in Los Angeles becomes a nocturnal freelance crime-scene cameraman feeding graphic footage to a morning news show.', 'movie-92.svg', 7.8),
('The Prestige', 2006, 'Christopher Nolan', 'Hugh Jackman, Christian Bale, Scarlett Johansson', 'Thriller', 'Two rival stage magicians in turn-of-the-century London become consumed by an escalating obsession to outdo each other''s greatest illusion at any cost.', 'movie-93.svg', 8.5),
('Logan', 2017, 'James Mangold', 'Hugh Jackman, Patrick Stewart, Dafne Keen', 'Action', 'In a bleak near future where mutants are nearly extinct, a weary, aging Logan must protect a young mutant girl with claws who is being hunted by a shadowy corporation.', 'movie-94.svg', 8.1),
('The Good, the Bad and the Ugly', 1966, 'Sergio Leone', 'Clint Eastwood, Lee Van Cleef, Eli Wallach', 'Action', 'Amid the chaos of the American Civil War, three gunslingers form an uneasy alliance and rivalry as they race to locate a buried cache of Confederate gold.', 'movie-95.svg', 8.8),
('Captain America: Civil War', 2016, 'Anthony Russo, Joe Russo', 'Chris Evans, Robert Downey Jr., Scarlett Johansson', 'Action', 'Political pressure to regulate superheroes fractures the Avengers into opposing factions led by Captain America and Iron Man as a personal vendetta escalates.', 'movie-96.svg', 7.8),
('Mortal Kombat', 2021, 'Simon McQuoid', 'Lewis Tan, Jessica McNamee, Joe Taslim', 'Action', 'Hunted by Sub-Zero''s assassin, MMA fighter Cole Young seeks out Earthrealm''s champions and awakens his hidden power ahead of a battle against Outworld.', 'movie-97.svg', 6.1),
('Mortal Kombat II', 2026, 'Simon McQuoid', 'Karl Urban, Lewis Tan, Tati Gabrielle', 'Action', 'Earthrealm''s champions join forces with Hollywood action star Johnny Cage to confront Shao Kahn and his forces in a high-stakes tournament clash.', 'movie-98.svg', 6.5),
('Ladybug & Cat Noir: The Movie', 2023, 'Jeremy Zag', 'Cristina Vee, Bryce Papenbrook, Keith Silverstein', 'Animation', 'Ordinary Paris teenager Marinette Dupain-Cheng becomes the superhero Ladybug and must team up with the charismatic Cat Noir to stop Hawk Moth from unleashing chaos across the city.', 'movie-99.svg', 6.1),
('The Whale', 2022, 'Darren Aronofsky', 'Brendan Fraser, Sadie Sink, Hong Chau', 'Drama', 'A reclusive, severely obese English teacher living in a small Idaho apartment attempts to reconnect with his estranged teenage daughter for one last chance at redemption.', 'movie-100.svg', 7.6);
