-- =====================================================
-- Reelhouse (Movie Library) - database schema
-- =====================================================
SET NAMES utf8mb4;
DROP TABLE IF EXISTS watchlist;
DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS movies;
-- users one row per account 
-- movies one row per movie
-- ratings which user rated which movie, from 1 to 10
-- watchlist which user saved which movie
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
('Mad Max Beyond Thunderdome',1985,'George Miller, George Ogilvie','Mel Gibson, Tina Turner','Action','Max is cheated out of his belongings and finds himself in Bartertown, a lawless trading city ruled by a ruthless queen. After a deadly arena fight, he ends up leading a tribe of lost children who dream of a better place.','movie-27.svg',6.2);
