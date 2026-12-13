-- =====================================================
-- EGYWORSE - Complete Database Schema (Movies + Series)
-- =====================================================
SET NAMES utf8mb4;

DROP TABLE IF EXISTS series_watchlist;
DROP TABLE IF EXISTS series_ratings;
DROP TABLE IF EXISTS series;
DROP TABLE IF EXISTS watchlist;
DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE movies (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  release_year SMALLINT NOT NULL,
  director VARCHAR(100),
  cast_main VARCHAR(255),
  genre VARCHAR(30) NOT NULL,
  summary TEXT,
  poster VARCHAR(150),
  imdb_rating DECIMAL(3,1),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE ratings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 10),
  UNIQUE (user_id, movie_id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (movie_id) REFERENCES movies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE watchlist (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, movie_id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (movie_id) REFERENCES movies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE series (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  release_year SMALLINT NOT NULL,
  seasons SMALLINT UNSIGNED NOT NULL,
  episodes SMALLINT UNSIGNED NOT NULL,
  creator VARCHAR(100),
  cast_main VARCHAR(255),
  genre VARCHAR(30) NOT NULL,
  summary TEXT,
  poster VARCHAR(150),
  imdb_rating DECIMAL(3,1),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE series_ratings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  series_id INT NOT NULL,
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 10),
  UNIQUE (user_id, series_id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (series_id) REFERENCES series(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE series_watchlist (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  series_id INT NOT NULL,
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, series_id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (series_id) REFERENCES series(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- 100 MOVIES
-- =====================================================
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
('The Godfather',1972,'Francis Ford Coppola','Marlon Brando, Al Pacino, James Caan','Drama','The aging patriarch of an organized crime dynasty transfers control of his clandestine empire to his reluctant youngest son.','movie-28.svg',9.2),
('The Godfather Part II',1974,'Francis Ford Coppola','Al Pacino, Robert De Niro, Robert Duvall','Drama','The early life and career of Vito Corleone in 1920s New York is portrayed while his son Michael expands and tightens his grip on the family crime syndicate.','movie-29.svg',9.0),
('The Godfather Part III',1990,'Francis Ford Coppola','Al Pacino, Diane Keaton, Andy Garcia','Drama','In the midst of trying to legitimize his business dealings in 1979 New York and Italy, an aging Michael Corleone seeks a suitable successor while confronting past sins.','movie-30.svg',7.6),
('Scarface',1983,'Brian De Palma','Al Pacino, Michelle Pfeiffer, Steven Bauer','Action','In 1980 Miami, a determined Cuban immigrant takes over a drug cartel and succumbs to greed, paranoia, and violence.','movie-31.svg',8.3),
('Carlito''s Way',1993,'Brian De Palma','Al Pacino, Sean Penn, Penelope Ann Miller','Thriller','A Puerto Rican former convict released from prison pledges to stay straight and leave New York, only to be pulled back into the criminal underworld.','movie-32.svg',7.9),
('Dog Day Afternoon',1975,'Sidney Lumet','Al Pacino, John Cazale, Charles Durning','Drama','Three amateur criminals rob a Brooklyn bank, only for a simple heist to spiral into a tense media-hyped hostage standoff.','movie-33.svg',8.0),
('Serpico',1973,'Sidney Lumet','Al Pacino, John Randolph, Jack Kehoe','Drama','An honest New York City cop blows the whistle on entrenched department-wide corruption and faces isolation and danger from fellow officers.','movie-34.svg',7.7),
('Heat',1995,'Michael Mann','Al Pacino, Robert De Niro, Val Kilmer','Action','A master thief and a relentless LAPD detective locked on opposite sides of the law find themselves mirroring each other across Los Angeles.','movie-35.svg',8.3),
('Casino',1995,'Martin Scorsese','Robert De Niro, Sharon Stone, Joe Pesci','Drama','In 1970s Las Vegas, a shrewd handicapper runs a mob-backed casino while a volatile enforcer and a complex hustler test every boundary.','movie-36.svg',8.2),
('Insomnia',2002,'Christopher Nolan','Al Pacino, Robin Williams, Hilary Swank','Thriller','A sleep-deprived detective investigating a murder in an Alaskan town where the sun never sets enters a psychological cat-and-mouse game with the prime suspect.','movie-37.svg',7.2),
('Blade Runner',1982,'Ridley Scott','Harrison Ford, Rutger Hauer, Sean Young','Sci-Fi','In a rain-soaked futuristic Los Angeles, a weary blade runner is tasked with hunting down four escaped bioengineered replicants.','movie-38.svg',8.1),
('Blade Runner 2049',2017,'Denis Villeneuve','Ryan Gosling, Harrison Ford, Ana de Armas','Sci-Fi','A young blade runner''s discovery of a long-buried secret leads him to track down former blade runner Rick Deckard, who has been missing for thirty years.','movie-39.svg',8.0),
('Inception',2010,'Christopher Nolan','Leonardo DiCaprio, Joseph Gordon-Levitt, Elliot Page','Sci-Fi','A skilled thief who steals secrets through dream-sharing technology is offered a chance to have his criminal history erased if he can plant an idea into a target''s mind.','movie-40.svg',8.8),
('Batman Begins',2005,'Christopher Nolan','Christian Bale, Michael Caine, Liam Neeson','Action','After training with the League of Shadows, Bruce Wayne returns to Gotham City to fight crime and corruption as the vigilante Batman.','movie-41.svg',8.2),
('The Dark Knight',2008,'Christopher Nolan','Christian Bale, Heath Ledger, Aaron Eckhart','Action','Batman, Lieutenant Gordon, and District Attorney Harvey Dent form an alliance to dismantle Gotham''s organized crime, only to be tested by the anarchic Joker.','movie-42.svg',9.0),
('The Dark Knight Rises',2012,'Christopher Nolan','Christian Bale, Tom Hardy, Anne Hathaway','Action','Eight years after taking the fall for Harvey Dent''s crimes, a reclusive Bruce Wayne returns as Batman when the ruthless Bane threatens to destroy Gotham.','movie-43.svg',8.4),
('The Batman',2022,'Matt Reeves','Robert Pattinson, Zoe Kravitz, Paul Dano','Action','In his second year fighting crime in a corrupt Gotham City, Batman uncovers a trail of riddles and family secrets leading to the Riddler.','movie-44.svg',7.8),
('Spider-Man: Homecoming',2017,'Jon Watts','Tom Holland, Michael Keaton, Robert Downey Jr.','Action','Eager to prove himself as a full-fledged Avenger under Tony Stark''s watch, young Peter Parker confronts the Vulture and his high-tech black-market weapons.','movie-45.svg',7.4),
('Spider-Man: Far From Home',2019,'Jon Watts','Tom Holland, Samuel L. Jackson, Jake Gyllenhaal','Action','During a school trip across Europe, Peter Parker is recruited by Nick Fury to team up with Mysterio against elemental threats.','movie-46.svg',7.4),
('Spider-Man: No Way Home',2021,'Jon Watts','Tom Holland, Zendaya, Benedict Cumberbatch','Action','With his secret identity exposed, Peter Parker asks Doctor Strange for help, accidentally tearing open the multiverse and bringing villains from other worlds into his own.','movie-47.svg',8.2),
('Spider-Man: Brand New Day',2026,'Destin Daniel Cretton','Tom Holland, Zendaya, Sadie Sink','Action','Anonymous and living in the wake of his world-altering sacrifice, Peter Parker faces street-level dangers, evolving powers, and fierce new threats in New York.','movie-48.svg',8.1),
('Shutter Island',2010,'Martin Scorsese','Leonardo DiCaprio, Mark Ruffalo, Ben Kingsley','Thriller','In 1954, a U.S. Marshal investigates the disappearance of a patient from a remote island psychiatric facility, uncovering unsettling truths about the island and himself.','movie-49.svg',8.2),
('Superman',2025,'James Gunn','David Corenswet, Rachel Brosnahan, Nicholas Hoult','Action','A young Clark Kent balances his journalism career at the Daily Planet and his moral ideals as Superman in a world full of metahumans and rivals.','movie-50.svg',7.4),
('Justice League: Doom',2012,'Lauren Montgomery','Kevin Conroy, Tim Daly, Nathan Fillion','Animation','Vandal Savage steals Batman''s contingency plans for neutralizing the Justice League and hires the Legion of Doom to execute them.','movie-51.svg',7.4),
('Justice League: The Flashpoint Paradox',2013,'Jay Oliva','Justin Chambers, Kevin McKidd, Michael B. Jordan','Animation','When Barry Allen wakes up in a fractured alternate timeline without his speed powers, he must team up with unlikely allies to restore reality.','movie-52.svg',8.0),
('Scent of a Woman',1992,'Martin Brest','Al Pacino, Chris O''Donnell, Gabrielle Anwar','Drama','A prep school student takes a weekend job assisting a cantankerous, blind retired Army lieutenant colonel in New York City.','movie-53.svg',8.0),
('Her',2013,'Spike Jonze','Joaquin Phoenix, Scarlett Johansson, Amy Adams','Romance','In a near-future Los Angeles, a lonely writer develops an intimate relationship with an intuitive operating system designed to learn and evolve.','movie-54.svg',8.0),
('Taxi Driver',1976,'Martin Scorsese','Robert De Niro, Jodie Foster, Cybill Shepherd','Drama','A lonely, insomniac Vietnam War veteran working late-night shifts as a cab driver in New York City spirals toward violent obsession.','movie-55.svg',8.2),
('Goodfellas',1990,'Martin Scorsese','Ray Liotta, Robert De Niro, Joe Pesci','Drama','The rise and volatile fall of Henry Hill and his associates in the New York mob over three decades.','movie-56.svg',8.7),
('Fight Club',1999,'David Fincher','Brad Pitt, Edward Norton, Helena Bonham Carter','Drama','An insomniac office worker and a charismatic soap maker form an underground fight club that spirals into a sweeping anti-establishment movement.','movie-57.svg',8.8),
('Se7en',1995,'David Fincher','Morgan Freeman, Brad Pitt, Kevin Spacey','Thriller','A veteran detective nearing retirement and his eager new partner hunt a methodical serial killer who uses the seven deadly sins as motifs.','movie-58.svg',8.6),
('Toy Story',1995,'John Lasseter','Tom Hanks, Tim Allen, Don Rickles','Animation','A cowboy doll feels threatened and jealous when a modern spaceman action figure becomes his young owner''s new favorite toy.','movie-59.svg',8.3),
('Toy Story 2',1999,'John Lasseter','Tom Hanks, Tim Allen, Joan Cusack','Animation','While Andy is away at camp, Woody is stolen by a toy collector, prompting Buzz and the gang to set off on a rescue mission.','movie-60.svg',7.9),
('Toy Story 3',2010,'Lee Unkrich','Tom Hanks, Tim Allen, Joan Cusack','Animation','As Andy prepares to leave for college, Woody, Buzz, and their toy friends are mistakenly sent to a chaotic daycare center.','movie-61.svg',8.3),
('Toy Story 4',2019,'Josh Cooley','Tom Hanks, Tim Allen, Annie Potts','Animation','Woody, Buzz, and Bonnie''s toys embark on a road trip where the arrival of a reluctant handmade toy named Forky leads to an unexpected reunion.','movie-62.svg',7.7),
('Toy Story 5',2026,'Andrew Stanton','Tom Hanks, Tim Allen, Joan Cusack','Animation','Woody, Buzz, Jessie, and the toys face a new challenge as screen time and high-tech gadgets change how kids play.','movie-63.svg',7.5),
('Once Upon a Time in Hollywood',2019,'Quentin Tarantino','Leonardo DiCaprio, Brad Pitt, Margot Robbie','Comedy','In 1969 Los Angeles, a fading TV actor and his longtime stunt double navigate a shifting Hollywood landscape.','movie-64.svg',7.6),
('Oppenheimer',2023,'Christopher Nolan','Cillian Murphy, Emily Blunt, Matt Damon','Drama','The story of American scientist J. Robert Oppenheimer and his role in the Manhattan Project that developed the first nuclear weapons.','movie-65.svg',8.3),
('The Odyssey',2026,'Christopher Nolan','Matt Damon, Tom Holland, Anne Hathaway','Action','Odysseus, king of Ithaca, embarks on a perilous ten-year journey home after the Trojan War across mythic seas and trials.','movie-66.svg',8.4),
('Uncharted',2022,'Ruben Fleischer','Tom Holland, Mark Wahlberg, Antonio Banderas','Action','Street-smart Nathan Drake teams up with seasoned treasure hunter Victor "Sully" Sullivan to track down a fortune lost by Ferdinand Magellan.','movie-67.svg',6.3),
('The Avengers',2012,'Joss Whedon','Robert Downey Jr., Chris Evans, Scarlett Johansson','Action','Earth''s mightiest heroes assemble for the first time when Loki threatens humanity with an alien army.','movie-68.svg',8.0),
('Avengers: Age of Ultron',2015,'Joss Whedon','Robert Downey Jr., Chris Evans, Mark Ruffalo','Action','When Tony Stark''s peacekeeping program goes awry, the Avengers must stop a self-aware artificial intelligence named Ultron from wiping out humanity.','movie-69.svg',7.3),
('Avengers: Infinity War',2018,'Anthony Russo, Joe Russo','Robert Downey Jr., Chris Hemsworth, Josh Brolin','Action','The Avengers and their allies risk everything to stop Thanos from collecting all six Infinity Stones and reshaping the universe.','movie-70.svg',8.4),
('Avengers: Endgame',2019,'Anthony Russo, Joe Russo','Robert Downey Jr., Chris Evans, Mark Ruffalo','Action','After the devastating events of Infinity War, the surviving Avengers mount one last time-spanning mission to undo Thanos''s actions and restore order.','movie-71.svg',8.4),
('Drive',2011,'Nicolas Winding Refn','Ryan Gosling, Carey Mulligan, Bryan Cranston','Thriller','A quiet Hollywood stunt driver who moonlights as a getaway driver finds his life unraveling after agreeing to help his neighbor''s husband.','movie-72.svg',7.8),
('Project Hail Mary',2026,'Phil Lord, Christopher Miller','Ryan Gosling, Sandra Hüller, Ken Leung','Sci-Fi','A science teacher wakes up alone aboard a spaceship light-years from Earth with amnesia and must piece together how to save humanity from extinction.','movie-73.svg',7.9),
('The Backrooms',2026,'Kane Parsons','Chiwetel Ejiofor, Renate Reinsve, Mark Duplass','Horror','Researchers and ordinary people confront a terrifying, shifting liminal dimension beyond reality that warps everything trapped inside.','movie-74.svg',7.1),
('A Minecraft Movie',2025,'Jared Hess','Jason Momoa, Jack Black, Emma Myers','Comedy','Four misfits are pulled through a mysterious portal into the blocky Overworld, where they must team up with an eccentric crafter named Steve to survive.','movie-75.svg',5.8),
('Prisoners',2013,'Denis Villeneuve','Hugh Jackman, Jake Gyllenhaal, Viola Davis','Thriller','When a father''s young daughter and her friend go missing, he takes matters into his own hands as a determined detective races against the clock.','movie-76.svg',8.1),
('(500) Days of Summer',2009,'Marc Webb','Joseph Gordon-Levitt, Zooey Deschanel','Romance','A hopeless romantic greeting-card writer reflects on the 500 days of his unconventional relationship with a free-spirited coworker who does not believe in true love.','movie-77.svg',7.7),
('John Wick',2014,'Chad Stahelski','Keanu Reeves, Michael Nyqvist, Alfie Allen','Action','An ex-hitman comes out of retirement to track down the gangsters that took everything from him, including a parting gift from his late wife.','movie-78.svg',7.4),
('John Wick: Chapter 2',2017,'Chad Stahelski','Keanu Reeves, Riccardo Scamarcio, Ian McShane','Action','Forced back into the criminal underworld by a former associate''s blood oath, John Wick travels to Rome to face deadly assassins.','movie-79.svg',7.4),
('John Wick: Chapter 3 - Parabellum',2019,'Chad Stahelski','Keanu Reeves, Halle Berry, Ian McShane','Action','Declared excommunicado with a massive bounty on his head, John Wick fights his way out of New York City with help from old allies.','movie-80.svg',7.4),
('John Wick: Chapter 4',2023,'Chad Stahelski','Keanu Reeves, Donnie Yen, Bill Skarsgård','Action','John Wick uncovers a path to defeating the High Table, but must first face a powerful new adversary with global alliances and old friends turned foes.','movie-81.svg',7.7),
('Justice League: War',2014,'Jay Oliva','Jason O''Mara, Alan Tudyk, Michelle Monaghan','Animation','As Darkseid''s forces invade Earth, suspicious heroes including Batman, Superman, Wonder Woman, Green Lantern, and The Flash clash before uniting as the Justice League.','movie-82.svg',7.2),
('Batman: Under the Red Hood',2010,'Brandon Vietti','Bruce Greenwood, Jensen Ackles, John DiMaggio','Animation','A ruthless new vigilante calling himself the Red Hood wages war on Gotham''s crime syndicates, forcing Batman to confront painful ghosts from his past.','movie-83.svg',8.0),
('The Karate Kid',1984,'John G. Avildsen','Ralph Macchio, Pat Morita, Elisabeth Shue','Drama','After moving to California and becoming the target of a cruel karate gang, a teenager is mentored in martial arts and life discipline by an unassuming handyman.','movie-84.svg',7.3),
('Cast Away',2000,'Robert Zemeckis','Tom Hanks, Helen Hunt, Nick Searcy','Drama','After a plane crash leaves a FedEx systems engineer stranded alone on a remote South Pacific island for years, he fights for physical and emotional survival.','movie-85.svg',7.8),
('A Clockwork Orange',1971,'Stanley Kubrick','Malcolm McDowell, Patrick Magee, Michael Bates','Sci-Fi','In a dystopian near-future Britain, a charismatic and violent delinquent undergoes an experimental aversion therapy designed to strip away his free will.','movie-86.svg',8.2),
('El Camino: A Breaking Bad Movie',2019,'Vince Gilligan','Aaron Paul, Jesse Plemons, Robert Forster','Thriller','Fleeing captivity, police, and his own haunted past in the wake of Walter White''s downfall, Jesse Pinkman seeks a fresh start and a way to disappear.','movie-87.svg',7.3),
('Interstellar',2014,'Christopher Nolan','Matthew McConaughey, Anne Hathaway, Jessica Chastain','Sci-Fi','With Earth facing ecological collapse, a team of astronauts travels through a wormhole near Saturn in search of a new habitable world for humanity.','movie-88.svg',8.7),
('2001: A Space Odyssey',1968,'Stanley Kubrick','Keir Dullea, Gary Lockwood, Douglas Rain','Sci-Fi','A mysterious black monolith linked to human evolution leads astronauts on a deep-space mission to Jupiter alongside the sentient computer HAL 9000.','movie-89.svg',8.3),
('K-19: The Widowmaker',2002,'Kathryn Bigelow','Harrison Ford, Liam Neeson, Peter Sarsgaard','Thriller','During the Cold War, a Soviet nuclear submarine suffers a catastrophic reactor coolant leak in the North Atlantic, forcing its captain and crew into a desperate race to prevent a nuclear disaster.','movie-90.svg',6.7),
('The Irishman',2019,'Martin Scorsese','Robert De Niro, Al Pacino, Joe Pesci','Drama','A truck driver and World War II veteran recounts his decades-long rise as a hitman and union fixer tied to the Bufalino crime family and Jimmy Hoffa.','movie-91.svg',7.8),
('Nightcrawler',2014,'Dan Gilroy','Jake Gyllenhaal, Rene Russo, Riz Ahmed','Thriller','Driven by ambition and devoid of moral limits, a petty thief in Los Angeles becomes a nocturnal freelance crime-scene cameraman feeding graphic footage to a morning news show.','movie-92.svg',7.8),
('The Prestige',2006,'Christopher Nolan','Hugh Jackman, Christian Bale, Scarlett Johansson','Thriller','Two rival stage magicians in turn-of-the-century London become consumed by an escalating obsession to outdo each other''s greatest illusion at any cost.','movie-93.svg',8.5),
('Logan',2017,'James Mangold','Hugh Jackman, Patrick Stewart, Dafne Keen','Action','In a bleak near future where mutants are nearly extinct, a weary, aging Logan must protect a young mutant girl with claws who is being hunted by a shadowy corporation.','movie-94.svg',8.1),
('The Good, the Bad and the Ugly',1966,'Sergio Leone','Clint Eastwood, Lee Van Cleef, Eli Wallach','Action','Amid the chaos of the American Civil War, three gunslingers form an uneasy alliance and rivalry as they race to locate a buried cache of Confederate gold.','movie-95.svg',8.8),
('Captain America: Civil War',2016,'Anthony Russo, Joe Russo','Chris Evans, Robert Downey Jr., Scarlett Johansson','Action','Political pressure to regulate superheroes fractures the Avengers into opposing factions led by Captain America and Iron Man as a personal vendetta escalates.','movie-96.svg',7.8),
('Mortal Kombat',2021,'Simon McQuoid','Lewis Tan, Jessica McNamee, Joe Taslim','Action','Hunted by Sub-Zero''s assassin, MMA fighter Cole Young seeks out Earthrealm''s champions and awakens his hidden power ahead of a battle against Outworld.','movie-97.svg',6.1),
('Mortal Kombat II',2026,'Simon McQuoid','Karl Urban, Lewis Tan, Tati Gabrielle','Action','Earthrealm''s champions join forces with Hollywood action star Johnny Cage to confront Shao Kahn and his forces in a high-stakes tournament clash.','movie-98.svg',6.5),
('Ladybug & Cat Noir: The Movie',2023,'Jeremy Zag','Cristina Vee, Bryce Papenbrook, Keith Silverstein','Animation','Ordinary Paris teenager Marinette Dupain-Cheng becomes the superhero Ladybug and must team up with the charismatic Cat Noir to stop Hawk Moth from unleashing chaos across the city.','movie-99.svg',6.1),
('The Whale',2022,'Darren Aronofsky','Brendan Fraser, Sadie Sink, Hong Chau','Drama','A reclusive, severely obese English teacher living in a small Idaho apartment attempts to reconnect with his estranged teenage daughter for one last chance at redemption.','movie-100.svg',7.6);

-- =====================================================
-- 50 SERIES (22 REQUESTED + 28 EXTRA, WITH SEASONS & EPISODES)
-- =====================================================
INSERT INTO series (title, release_year, seasons, episodes, creator, cast_main, genre, summary, poster, imdb_rating) VALUES
-- 22 Requested Series
('Invincible',2021,4,25,'Robert Kirkman','Steven Yeun, J.K. Simmons, Sandra Oh','Animation','Mark Grayson inherits superpowers from his father, Omni-Man, Earth''s strongest hero, only to uncover a dark truth behind his family''s mission.','series-1.svg',8.7),
('The Boys',2019,5,40,'Eric Kripke','Karl Urban, Jack Quaid, Antony Starr','Action','A group of vigilantes sets out to take down corrupt, reckless superheroes controlled by a powerful conglomerate.','series-2.svg',8.7),
('Stranger Things',2016,5,42,'The Duffer Brothers','Millie Bobby Brown, Finn Wolfhard, Winona Ryder','Sci-Fi','In 1980s Indiana, a group of kids uncovers secret government experiments, supernatural mysteries, and the Upside Down.','series-3.svg',8.7),
('Breaking Bad',2008,5,62,'Vince Gilligan','Bryan Cranston, Aaron Paul, Anna Gunn','Drama','A high school chemistry teacher diagnosed with terminal cancer partners with a former student to manufacture and sell methamphetamine.','series-4.svg',9.5),
('The Good Doctor',2017,7,126,'David Shore','Freddie Highmore, Richard Schiff, Antonia Thomas','Drama','Dr. Shaun Murphy, a young surgeon with autism and savant syndrome, joins a prestigious hospital surgical unit.','series-5.svg',8.0),
('Better Call Saul',2015,6,63,'Vince Gilligan, Peter Gould','Bob Odenkirk, Rhea Seehorn, Jonathan Banks','Drama','The prequel to Breaking Bad following small-time lawyer Jimmy McGill as he transforms into criminal attorney Saul Goodman.','series-6.svg',9.0),
('Game of Thrones',2011,8,73,'David Benioff, D.B. Weiss','Emilia Clarke, Peter Dinklage, Kit Harington','Action','Noble families wage a brutal war for control of the Iron Throne across Westeros while an ancient threat rises in the north.','series-7.svg',9.2),
('Dark',2017,3,26,'Baran bo Odar, Jantje Friese','Louis Hofmann, Lisa Vicari, Maja Schöne','Sci-Fi','Missing children in a German town expose a multi-generational time-travel mystery linking four intertwined families.','series-8.svg',8.7),
('Mr. Robot',2015,4,45,'Sam Esmail','Rami Malek, Christian Slater, Carly Chaikin','Thriller','A brilliant yet anxious cybersecurity engineer and hacker is recruited by an underground anarchist group to take down a massive corporation.','series-9.svg',8.5),
('Rick and Morty',2013,9,81,'Dan Harmon, Justin Roiland','Ian Cardoni, Harry Belden, Sarah Chalke','Animation','An eccentric, nihilistic scientist drags his grandson Morty into chaotic, dimension-hopping adventures across the multiverse.','series-10.svg',9.1),
('Avatar: The Last Airbender',2005,3,61,'Michael Dante DiMartino, Bryan Konietzko','Zach Tyler Eisen, Mae Whitman, Jack DeSena','Animation','Aang, the long-lost Avatar who can bend all four elements, must master his powers and end the Fire Nation''s war.','series-11.svg',9.3),
('Batman: The Animated Series',1992,2,85,'Bruce Timm, Eric Radomski','Kevin Conroy, Mark Hamill, Efrem Zimbalist Jr.','Animation','Bruce Wayne fights crime in a noir-styled Gotham City against iconic villains including the Joker, Catwoman, and Mr. Freeze.','series-12.svg',9.0),
('The Spectacular Spider-Man',2008,2,26,'Greg Weisman, Victor Cook','Josh Keaton, Lacey Chabert, James Arnold Taylor','Animation','A teenage Peter Parker balances high school, part-time work, and super-villains in his early days as Spider-Man.','series-13.svg',8.9),
('Cyberpunk: Edgerunners',2022,1,10,'Hiroyuki Imaishi','Kenjiro Tsuda, Aoi Yuki, Tomoyo Kurosawa','Animation','In a cyberware-obsessed Night City, a street kid becomes a mercenary edgerunner to survive against corporate and gang threats.','series-14.svg',8.3),
('Miraculous: Tales of Ladybug & Cat Noir',2015,7,156,'Thomas Astruc','Cristina Vee, Bryce Papenbrook, Keith Silverstein','Animation','Two Paris teens transform into Ladybug and Cat Noir using magical Miraculous jewels to protect the city from akumatized villains.','series-15.svg',7.6),
('The Boondocks',2005,4,55,'Aaron McGruder','Regina King, John Witherspoon, Gary Anthony Williams','Animation','Two sharp-tongued brothers move from Chicago to a quiet suburban neighborhood with their short-tempered grandfather.','series-16.svg',8.5),
('Daredevil',2015,3,39,'Drew Goddard','Charlie Cox, Deborah Ann Woll, Vincent D''Onofrio','Action','Blinded as a boy with heightened senses, lawyer Matt Murdock fights crime in Hell''s Kitchen by night against Wilson Fisk.','series-17.svg',8.6),
('The Walking Dead',2010,11,177,'Frank Darabont','Andrew Lincoln, Norman Reedus, Melissa McBride','Horror','Sheriff''s deputy Rick Grimes leads a group of survivors through a post-apocalyptic world overrun by walkers and rival factions.','series-18.svg',8.1),
('The Last of Us',2023,2,16,'Craig Mazin, Neil Druckmann','Pedro Pascal, Bella Ramsey, Gabriel Luna','Drama','A hardened survivor smuggles a young immune girl across a post-pandemic America.','series-19.svg',8.7),
('The Punisher',2017,2,26,'Steve Lightfoot','Jon Bernthal, Ebon Moss-Bachrach, Ben Barnes','Action','After his family is murdered, former Marine Frank Castle wages a lethal one-man war against criminal conspiracies.','series-20.svg',8.5),
('Moon Knight',2022,1,6,'Mohamed Diab, Justin Benson, Aaron Moorhead','Oscar Isaac, Ethan Hawke, May Calamawy','Action','A mild-mannered museum worker discovers he shares a body with a mercenary and becomes the avatar of an Egyptian moon god.','series-21.svg',7.3),
('What If...?',2021,3,26,'Bryan Andrews','Jeffrey Wright, Hayley Atwell, Benedict Cumberbatch','Animation','The Watcher narrates alternate MCU timelines where major moments play out in unexpected ways.','series-22.svg',7.4),

-- 28 Extra Series to Complete 50 Total Series
('Arcane',2021,2,18,'Pascal Charrue, Arnaud Delord','Hailee Steinfeld, Ella Purnell, Katie Leung','Animation','Tensions between the wealthy city of Piltover and the underground district of Zaun escalate alongside dangerous hextech inventions.','series-23.svg',9.0),
('Severance',2022,2,19,'Ben Stiller, Aoife McArdle','Adam Scott, Britt Lower, John Turturro','Sci-Fi','Office workers undergo a surgical procedure that separates their work memories from their personal memories.','series-24.svg',8.7),
('The Sopranos',1999,6,86,'David Chase','James Gandolfini, Edie Falco, Lorraine Bracco','Drama','New Jersey mob boss Tony Soprano balances family life and criminal leadership while attending therapy for panic attacks.','series-25.svg',9.2),
('Peaky Blinders',2013,6,36,'Steven Knight','Cillian Murphy, Paul Anderson, Helen McCrory','Drama','Tommy Shelby leads an ambitious street gang in post-WWI Birmingham as they expand into legitimate and illicit power.','series-26.svg',8.8),
('Sherlock',2010,4,13,'Mark Gatiss, Steven Moffat','Benedict Cumberbatch, Martin Freeman, Una Stubbs','Thriller','A modern-day adaptation of Arthur Conan Doyle''s detective stories set in London with Sherlock Holmes and Dr. John Watson.','series-27.svg',9.1),
('Chernobyl',2019,1,5,'Johan Renck','Jared Harris, Stellan Skarsgård, Emily Watson','Drama','A dramatization of the 1986 nuclear disaster and the heroic, costly cleanup efforts to contain the fallout.','series-28.svg',9.3),
('Succession',2018,4,39,'Jesse Armstrong','Brian Cox, Jeremy Strong, Kieran Culkin','Drama','The aging patriarch of a global media empire sparks a ruthless power struggle among his children over who will take control.','series-29.svg',8.9),
('Fargo',2014,5,51,'Noah Hawley','Billy Bob Thornton, Martin Freeman, Allison Tolman','Thriller','An anthology crime drama filled with dark humor, ordinary people in over their heads, and escalating violence.','series-30.svg',8.9),
('True Detective',2014,4,30,'Nic Pizzolatto','Matthew McConaughey, Woody Harrelson, Mahershala Ali','Thriller','Anthology crime mysteries following detectives haunted by dark cases across different eras and locations.','series-31.svg',8.9),
('Dexter',2006,8,96,'James Manos Jr.','Michael C. Hall, Jennifer Carpenter, David Zayas','Thriller','A Miami blood-spatter analyst leads a double life as a vigilante serial killer who targets other murderers.','series-32.svg',8.7),
('The Bear',2022,3,28,'Christopher Storer','Jeremy Allen White, Ayo Edebiri, Ebon Moss-Bachrach','Drama','A young fine-dining chef returns home to Chicago to run his late brother''s chaotic sandwich shop.','series-33.svg',8.5),
('Andor',2022,2,24,'Tony Gilroy','Diego Luna, Stellan Skarsgård, Genevieve O''Reilly','Sci-Fi','Set before Rogue One, Cassian Andor is drawn into the growing rebellion against the Galactic Empire.','series-34.svg',8.4),
('Loki',2021,2,12,'Kate Herron','Tom Hiddleston, Owen Wilson, Sophia Di Martino','Sci-Fi','After escaping with the Tesseract, Loki is recruited by the Time Variance Authority to fix fractured timelines.','series-35.svg',8.2),
('The Witcher',2019,3,24,'Lauren Schmidt Hissrich','Henry Cavill, Anya Chalotra, Freya Allan','Action','Monster hunter Geralt of Rivia navigates a continent of beasts, sorcery, and political intrigue.','series-36.svg',8.0),
('Peacemaker',2022,2,16,'James Gunn','John Cena, Danielle Brooks, Freddie Stroma','Action','A ruthless vigilante who believes in peace at any cost is assigned to a covert black-ops mission.','series-37.svg',8.3),
('Attack on Titan',2013,4,94,'Tetsuro Araki, Yuichiro Hayashi','Yuki Kaji, Yui Ishikawa, Marina Inoue','Animation','Humanity lives behind giant walls to survive man-eating Titans until a shocking secret changes the war forever.','series-38.svg',9.1),
('Death Note',2006,1,37,'Tetsuro Araki','Mamoru Miyano, Kappei Yamaguchi, Aya Hirano','Animation','A brilliant high school student finds a supernatural notebook that kills anyone whose name and face he writes inside.','series-39.svg',8.9),
('Vinland Saga',2019,2,48,'Shuhei Yabuta','Yuto Uemura, Kensho Ono, Akio Otsuka','Animation','A young Norse warrior seeks vengeance for his father''s murder amid Viking invasions and brutal battles.','series-40.svg',8.8),
('Fullmetal Alchemist: Brotherhood',2009,1,64,'Yasuhiro Irie','Romi Park, Rie Kugimiya, Shin-ichiro Miki','Animation','Two alchemist brothers search for the Philosopher''s Stone to restore their bodies after a failed taboo experiment.','series-41.svg',9.1),
('Jujutsu Kaisen',2020,2,47,'Sunghoo Park','Junya Enoki, Yuma Uchida, Asami Seto','Animation','A high schooler swallows a cursed object and enters a secret society of sorcerers fighting supernatural Curses.','series-42.svg',8.5),
('Demon Slayer: Kimetsu no Yaiba',2019,4,55,'Haruo Sotozaki','Natsuki Hanae, Akari Kito, Hiro Shimono','Animation','Tanjiro Kamado joins the Demon Slayer Corps to turn his sister Nezuko back into a human and avenge his family.','series-43.svg',8.6),
('Samurai Jack',2001,5,62,'Genndy Tartakovsky','Phil LaMarr, Mako, Greg Baldwin','Animation','Sent into a dystopian future by the demon Aku, a samurai searches for a way back to his own time.','series-44.svg',8.7),
('Gravity Falls',2012,2,40,'Alex Hirsch','Jason Ritter, Kristen Schaal, Alex Hirsch','Animation','Twins Dipper and Mabel spend the summer with their Grunkle Stan in a town full of supernatural oddities.','series-45.svg',8.9),
('The Office (US)',2005,9,201,'Greg Daniels','Steve Carell, Rainn Wilson, John Krasinski','Comedy','A mockumentary look at the daily routines, quirks, and relationships at a Scranton paper company branch.','series-46.svg',9.0),
('Brooklyn Nine-Nine',2013,8,153,'Dan Goor, Michael Schur','Andy Samberg, Stephanie Beatriz, Andre Braugher','Comedy','A talented but immature NYPD detective and his precinct colleagues solve cases while dealing with a deadpan captain.','series-47.svg',8.4),
('Ted Lasso',2020,3,34,'Bill Lawrence, Jason Sudeikis','Jason Sudeikis, Brett Goldstein, Hannah Waddingham','Comedy','An optimistic American college football coach is hired to manage an English Premier League soccer team despite knowing little about the sport.','series-48.svg',8.8),
('House of the Dragon',2022,2,18,'Ryan Condal, George R.R. Martin','Matt Smith, Emma D''Arcy, Olivia Cooke','Action','Set two centuries before Game of Thrones, House Targaryen faces a bitter civil war over succession.','series-49.svg',8.4),
('Fallout',2024,1,8,'Geneva Robertson-Dworet, Graham Wagner','Ella Purnell, Aaron Moten, Walton Goggins','Sci-Fi','A vault dweller ventures into a harsh, retro-futuristic wasteland centuries after nuclear devastation.','series-50.svg',8.3);