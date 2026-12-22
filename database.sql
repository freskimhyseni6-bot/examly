CREATE DATABASE IF NOT EXISTS examly CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE examly;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS answers, exam_attempts, questions, exams, subjects, users;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','teacher','student') NOT NULL DEFAULT 'student',
  status ENUM('active','disabled') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE subjects (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_subjects_name (name)
) ENGINE=InnoDB;

CREATE TABLE exams (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(150) NOT NULL,
  description TEXT NULL,
  subject_id INT UNSIGNED NOT NULL,
  teacher_id INT UNSIGNED NOT NULL,
  duration_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 30,
  pass_mark TINYINT UNSIGNED NOT NULL DEFAULT 50,
  status ENUM('draft','published') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_exams_teacher (teacher_id),
  CONSTRAINT fk_exams_subject FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
  CONSTRAINT fk_exams_teacher FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE questions (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  exam_id INT UNSIGNED NOT NULL,
  question_text TEXT NOT NULL,
  option_a VARCHAR(255) NOT NULL,
  option_b VARCHAR(255) NOT NULL,
  option_c VARCHAR(255) NOT NULL,
  option_d VARCHAR(255) NOT NULL,
  correct_option ENUM('A','B','C','D') NOT NULL,
  marks TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  KEY idx_questions_exam (exam_id),
  CONSTRAINT fk_questions_exam FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE exam_attempts (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  exam_id INT UNSIGNED NOT NULL,
  student_id INT UNSIGNED NOT NULL,
  started_at DATETIME NOT NULL,
  submitted_at DATETIME NULL,
  score INT NOT NULL DEFAULT 0,
  total_marks INT NOT NULL DEFAULT 0,
  percentage DECIMAL(5,2) NOT NULL DEFAULT 0,
  status ENUM('in_progress','submitted','expired') NOT NULL DEFAULT 'in_progress',
  PRIMARY KEY (id),
  UNIQUE KEY uq_attempt_once (exam_id, student_id),
  KEY idx_attempts_student (student_id),
  CONSTRAINT fk_attempts_exam FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE,
  CONSTRAINT fk_attempts_student FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE answers (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  attempt_id INT UNSIGNED NOT NULL,
  question_id INT UNSIGNED NOT NULL,
  selected_option ENUM('A','B','C','D') NULL,
  is_correct TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_answer (attempt_id, question_id),
  KEY idx_answers_question (question_id),
  CONSTRAINT fk_answers_attempt FOREIGN KEY (attempt_id) REFERENCES exam_attempts(id) ON DELETE CASCADE,
  CONSTRAINT fk_answers_question FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------- Sample data (demo passwords: Admin@123 / Teacher@123 / Student@123) ----------

INSERT INTO users (id,name,email,password,role) VALUES
(1,'Admin User','admin@examly.test','$2y$10$7XEBNkJKYLnyR50tTAsm3Of3rrr3VbtXHCxslmiMjnsIYC0W2JfCW','admin'),
(2,'Arben Krasniqi','teacher1@examly.test','$2y$10$gpexxtjRduPJU8ECop.OsulmJLd3P6TXNpBvX4kDLykhFtUeu3ddW','teacher'),
(3,'Besa Gashi','teacher2@examly.test','$2y$10$gpexxtjRduPJU8ECop.OsulmJLd3P6TXNpBvX4kDLykhFtUeu3ddW','teacher'),
(4,'Era Hoxha','student1@examly.test','$2y$10$PyTwQGp38jamrilbL9WcIOrur7wTAbLUg/TYds8E4OwTWM4zpbKVu','student'),
(5,'Dren Berisha','student2@examly.test','$2y$10$PyTwQGp38jamrilbL9WcIOrur7wTAbLUg/TYds8E4OwTWM4zpbKVu','student'),
(6,'Lira Morina','student3@examly.test','$2y$10$PyTwQGp38jamrilbL9WcIOrur7wTAbLUg/TYds8E4OwTWM4zpbKVu','student'),
(7,'Blerim Kelmendi','student4@examly.test','$2y$10$PyTwQGp38jamrilbL9WcIOrur7wTAbLUg/TYds8E4OwTWM4zpbKVu','student'),
(8,'Fjolla Rama','student5@examly.test','$2y$10$PyTwQGp38jamrilbL9WcIOrur7wTAbLUg/TYds8E4OwTWM4zpbKVu','student');

INSERT INTO subjects (id,name,description) VALUES
(1,'Mathematics','Algebra, geometry and arithmetic'),
(2,'Computer Science','Programming, databases and the web'),
(3,'English','Grammar, vocabulary and comprehension'),
(4,'Physics','Mechanics, energy and waves');

INSERT INTO exams (id,title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES
(1,'Algebra Basics Quiz','Linear equations, powers and simple factoring.',1,2,15,50,'published'),
(2,'PHP & MySQL Fundamentals','Core PHP syntax, PDO and SQL basics.',2,3,20,60,'published'),
(3,'English Grammar Test','Tenses, articles and prepositions.',3,2,10,50,'published'),
(4,'Newton''s Laws (draft)','Forces and motion — still being written.',4,3,25,50,'draft');

INSERT INTO questions (id,exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
(1,1,'Solve: 2x + 6 = 14','x = 2','x = 4','x = 6','x = 10','B',1),
(2,1,'What is 3² + 4²?','7','12','25','49','C',1),
(3,1,'Factor: x² − 9','(x−3)(x+3)','(x−9)(x+1)','(x−3)²','(x+9)(x−1)','A',2),
(4,1,'If y = 3x − 2, what is y when x = 5?','11','13','15','17','B',1),
(5,1,'Simplify: (2a)(3a²)','5a³','6a³','6a²','5a²','B',1),
(6,2,'Which function starts a PHP session?','session_open()','session_start()','start_session()','new_session()','B',1),
(7,2,'Which PDO method runs a prepared statement?','execute()','fetch()','commit()','bind()','A',1),
(8,2,'Which SQL clause filters rows?','ORDER BY','GROUP BY','WHERE','LIMIT','C',1),
(9,2,'Which function hashes a password in PHP?','md5()','sha1()','crypt_plain()','password_hash()','D',2),
(10,2,'A PRIMARY KEY column must be…','Unique and not NULL','Always text','Auto-deleted','A foreign key','A',1),
(11,2,'Which SQL command removes a table?','DELETE TABLE','DROP TABLE','REMOVE TABLE','CUT TABLE','B',1),
(12,3,'She ___ to school every day.','go','goes','going','gone','B',1),
(13,3,'Choose the correct article: ___ umbrella','a','an','the','no article','B',1),
(14,3,'I have lived here ___ 2019.','for','since','during','from','B',1),
(15,3,'Past tense of ''buy'' is…','buyed','boughten','bought','buying','C',1),
(16,3,'Choose the correct preposition: interested ___ music','on','at','in','for','C',2),
(17,4,'Newton''s first law is also called the law of…','Gravity','Inertia','Momentum','Energy','B',1),
(18,4,'F = ma means force equals…','mass × acceleration','mass ÷ speed','speed × time','weight × height','A',1),
(19,4,'The SI unit of force is the…','Joule','Watt','Newton','Pascal','C',1);

INSERT INTO exam_attempts (id,exam_id,student_id,started_at,submitted_at,score,total_marks,percentage,status) VALUES
(1,1,4,DATE_SUB(NOW(), INTERVAL 6 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 6 DAY), INTERVAL 11 MINUTE),6,6,100.0,'submitted'),
(2,2,4,DATE_SUB(NOW(), INTERVAL 4 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 4 DAY), INTERVAL 7 MINUTE),5,7,71.43,'submitted'),
(3,3,4,DATE_SUB(NOW(), INTERVAL 2 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 2 DAY), INTERVAL 8 MINUTE),6,6,100.0,'submitted'),
(4,1,5,DATE_SUB(NOW(), INTERVAL 5 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 5 DAY), INTERVAL 13 MINUTE),5,6,83.33,'submitted'),
(5,2,5,DATE_SUB(NOW(), INTERVAL 3 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 3 DAY), INTERVAL 7 MINUTE),3,7,42.86,'submitted'),
(6,3,5,DATE_SUB(NOW(), INTERVAL 1 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 1 DAY), INTERVAL 4 MINUTE),2,6,33.33,'submitted'),
(7,1,6,DATE_SUB(NOW(), INTERVAL 6 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 6 DAY), INTERVAL 8 MINUTE),6,6,100.0,'submitted'),
(8,3,6,DATE_SUB(NOW(), INTERVAL 3 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 3 DAY), INTERVAL 4 MINUTE),4,6,66.67,'submitted'),
(9,1,7,DATE_SUB(NOW(), INTERVAL 2 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 2 DAY), INTERVAL 10 MINUTE),4,6,66.67,'submitted'),
(10,2,7,DATE_SUB(NOW(), INTERVAL 1 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 1 DAY), INTERVAL 10 MINUTE),7,7,100.0,'submitted'),
(11,1,8,DATE_SUB(NOW(), INTERVAL 0 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 0 DAY), INTERVAL 6 MINUTE),5,6,83.33,'submitted'),
(12,3,8,DATE_SUB(NOW(), INTERVAL 0 DAY),DATE_ADD(DATE_SUB(NOW(), INTERVAL 0 DAY), INTERVAL 7 MINUTE),4,6,66.67,'submitted');

INSERT INTO answers (attempt_id,question_id,selected_option,is_correct) VALUES
(1,1,'B',1),
(1,2,'C',1),
(1,3,'A',1),
(1,4,'B',1),
(1,5,'B',1),
(2,6,'B',1),
(2,7,'A',1),
(2,8,'C',1),
(2,9,'A',0),
(2,10,'A',1),
(2,11,'B',1),
(3,12,'B',1),
(3,13,'B',1),
(3,14,'B',1),
(3,15,'C',1),
(3,16,'C',1),
(4,1,'D',0),
(4,2,'C',1),
(4,3,'A',1),
(4,4,'B',1),
(4,5,'B',1),
(5,6,'C',0),
(5,7,'A',1),
(5,8,'A',0),
(5,9,'C',0),
(5,10,'A',1),
(5,11,'B',1),
(6,12,'B',1),
(6,13,'B',1),
(6,14,'A',0),
(6,15,'B',0),
(6,16,'D',0),
(7,1,'B',1),
(7,2,'C',1),
(7,3,'A',1),
(7,4,'B',1),
(7,5,'B',1),
(8,12,'D',0),
(8,13,'B',1),
(8,14,'B',1),
(8,15,'B',0),
(8,16,'C',1),
(9,1,'D',0),
(9,2,'D',0),
(9,3,'A',1),
(9,4,'B',1),
(9,5,'B',1),
(10,6,'B',1),
(10,7,'A',1),
(10,8,'C',1),
(10,9,'D',1),
(10,10,'A',1),
(10,11,'B',1),
(11,1,'B',1),
(11,2,'C',1),
(11,3,'A',1),
(11,4,'A',0),
(11,5,'B',1),
(12,12,'B',1),
(12,13,'A',0),
(12,14,'B',1),
(12,15,'D',0),
(12,16,'C',1);

-- ---------- add_quizzes.sql ----------
-- Examly: 40 extra quizzes (5 questions each). Import via phpMyAdmin → select the `examly` database → Import.
-- Safe to re-run: it removes these 40 titles first, then re-adds them. Quizzes are assigned to the demo teachers and published.
USE examly;
DELETE FROM exams WHERE title IN ('Fractions & Percentages','Geometry Essentials','Number Theory Starter','Statistics Basics','Algebra: Equations Level 2','HTML5 Fundamentals','CSS3 Basics','JavaScript Basics','SQL Queries','Networking Basics','Computer Hardware & Software','Vocabulary: Synonyms','Antonyms Challenge','Punctuation & Spelling','Parts of Speech','Energy & Work','Electricity Basics','Waves & Sound','Motion & Speed','Periodic Table Basics','Acids, Bases & pH','States of Matter','Chemical Formulas & Reactions','Cells & Microscopy','Human Body Systems','Genetics & Evolution Intro','Ecology & Plants','Ancient Civilizations','World Wars','Renaissance & Exploration','Balkan Basics: History & Capitals','World Capitals','Continents & Oceans','Rivers, Mountains & Deserts','Europe Geography','Science Trivia','Technology & Inventions','Sports & Olympics','Art, Music & Literature','Health & Everyday Life');
INSERT IGNORE INTO subjects (name, description) VALUES ('Chemistry','Matter, reactions and the periodic table'), ('Biology','Living things, cells and the human body'), ('History','Ancient to modern history'), ('Geography','Countries, capitals and landscapes'), ('General Knowledge','Mixed trivia and everyday facts');
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Fractions & Percentages','Everyday fractions, decimals and percentages.',(SELECT id FROM subjects WHERE name='Mathematics'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Fractions & Percentages' LIMIT 1),'What is 1/2 + 1/4?','3/4','2/6','3/8','1/8','A',1),
((SELECT id FROM exams WHERE title='Fractions & Percentages' LIMIT 1),'What is 25% of 80?','25','40','15','20','D',1),
((SELECT id FROM exams WHERE title='Fractions & Percentages' LIMIT 1),'0.75 written as a fraction is…','7/5','1/75','3/5','3/4','D',1),
((SELECT id FROM exams WHERE title='Fractions & Percentages' LIMIT 1),'3/5 as a percentage is…','65%','60%','35%','53%','B',1),
((SELECT id FROM exams WHERE title='Fractions & Percentages' LIMIT 1),'What is 10% of 250?','2.5','25','50','10','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Geometry Essentials','Angles, area and shapes.',(SELECT id FROM subjects WHERE name='Mathematics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Geometry Essentials' LIMIT 1),'The angles of a triangle add up to…','360°','270°','180°','90°','C',1),
((SELECT id FROM exams WHERE title='Geometry Essentials' LIMIT 1),'Area of a rectangle 5 cm by 3 cm?','16 cm²','15 cm²','8 cm²','30 cm²','B',1),
((SELECT id FROM exams WHERE title='Geometry Essentials' LIMIT 1),'Circumference of a circle is…','πr²','2r','2πr','πr','C',1),
((SELECT id FROM exams WHERE title='Geometry Essentials' LIMIT 1),'How many sides does a hexagon have?','6','8','7','5','A',1),
((SELECT id FROM exams WHERE title='Geometry Essentials' LIMIT 1),'A right angle measures…','60°','180°','90°','45°','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Number Theory Starter','Primes, factors and multiples.',(SELECT id FROM subjects WHERE name='Mathematics'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Number Theory Starter' LIMIT 1),'The smallest prime number is…','1','3','0','2','D',1),
((SELECT id FROM exams WHERE title='Number Theory Starter' LIMIT 1),'Which of these is prime?','21','27','17','15','C',1),
((SELECT id FROM exams WHERE title='Number Theory Starter' LIMIT 1),'The GCD of 12 and 18 is…','3','12','6','9','C',1),
((SELECT id FROM exams WHERE title='Number Theory Starter' LIMIT 1),'The LCM of 4 and 6 is…','2','12','10','24','B',1),
((SELECT id FROM exams WHERE title='Number Theory Starter' LIMIT 1),'7 × 8 equals…','48','56','54','63','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Statistics Basics','Mean, median, mode and probability.',(SELECT id FROM subjects WHERE name='Mathematics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Statistics Basics' LIMIT 1),'The mean of 2, 4, 6, 8 is…','20','5','4','6','B',1),
((SELECT id FROM exams WHERE title='Statistics Basics' LIMIT 1),'The median of 1, 3, 5, 7, 9 is…','7','5','9','3','B',1),
((SELECT id FROM exams WHERE title='Statistics Basics' LIMIT 1),'The mode of 2, 3, 3, 4, 5 is…','5','3','2','4','B',1),
((SELECT id FROM exams WHERE title='Statistics Basics' LIMIT 1),'The range of 4, 9, 15 is…','5','15','11','19','C',1),
((SELECT id FROM exams WHERE title='Statistics Basics' LIMIT 1),'Probability of heads on a fair coin?','1/2','2','1/4','1','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Algebra: Equations Level 2','One-step and two-step equations.',(SELECT id FROM subjects WHERE name='Mathematics'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Algebra: Equations Level 2' LIMIT 1),'Solve 3x = 21','x = 63','x = 6','x = 7','x = 8','C',1),
((SELECT id FROM exams WHERE title='Algebra: Equations Level 2' LIMIT 1),'Solve x/4 = 5','x = 9','x = 20','x = 1','x = 25','B',1),
((SELECT id FROM exams WHERE title='Algebra: Equations Level 2' LIMIT 1),'Solve 5x − 3 = 12','x = 4','x = 9','x = 2','x = 3','D',1),
((SELECT id FROM exams WHERE title='Algebra: Equations Level 2' LIMIT 1),'Expand (x + 2)(x + 3)','x² + 6x + 5','x² + 5x + 6','x² + 6','x² + 5x + 5','B',1),
((SELECT id FROM exams WHERE title='Algebra: Equations Level 2' LIMIT 1),'What is 2³?','8','9','6','5','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('HTML5 Fundamentals','Core HTML tags and attributes.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='HTML5 Fundamentals' LIMIT 1),'Which tag creates the largest heading?','<h6>','<header>','<head>','<h1>','D',1),
((SELECT id FROM exams WHERE title='HTML5 Fundamentals' LIMIT 1),'Which attribute sets a link''s destination?','url','href','link','src','B',1),
((SELECT id FROM exams WHERE title='HTML5 Fundamentals' LIMIT 1),'Which tag makes an unordered list?','<li>','<ol>','<list>','<ul>','D',1),
((SELECT id FROM exams WHERE title='HTML5 Fundamentals' LIMIT 1),'Which tag embeds an image?','<img>','<image>','<src>','<pic>','A',1),
((SELECT id FROM exams WHERE title='HTML5 Fundamentals' LIMIT 1),'HTML stands for…','Hyperlinks and Text Markup Language','HyperText Markup Language','High Text Machine Language','HyperTool Multi Language','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('CSS3 Basics','Selectors, properties and layout.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='CSS3 Basics' LIMIT 1),'CSS stands for…','Colorful Style Syntax','Cascading Style Sheets','Creative Style System','Computer Style Sheets','B',1),
((SELECT id FROM exams WHERE title='CSS3 Basics' LIMIT 1),'Which property sets text colour?','font-color','text-color','color','fgcolor','C',1),
((SELECT id FROM exams WHERE title='CSS3 Basics' LIMIT 1),'Which selector targets a class named box?','.box','#box','&box','*box','A',1),
((SELECT id FROM exams WHERE title='CSS3 Basics' LIMIT 1),'Which property adds space outside an element''s border?','margin','border','outline','padding','A',1),
((SELECT id FROM exams WHERE title='CSS3 Basics' LIMIT 1),'Which display value enables Flexbox?','none','inline','block','flex','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('JavaScript Basics','Variables, types and operators.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='JavaScript Basics' LIMIT 1),'Which keyword declares a block-scoped variable?','var','dim','let','int','C',1),
((SELECT id FROM exams WHERE title='JavaScript Basics' LIMIT 1),'typeof "hello" returns…','string','str','char','text','A',1),
((SELECT id FROM exams WHERE title='JavaScript Basics' LIMIT 1),'Which prints to the browser console?','print()','echo()','console.log()','log.console()','C',1),
((SELECT id FROM exams WHERE title='JavaScript Basics' LIMIT 1),'What is "5" + 3 in JavaScript?','undefined','8','NaN','"53"','D',1),
((SELECT id FROM exams WHERE title='JavaScript Basics' LIMIT 1),'Which is the strict equality operator?','=','==','!=','===','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('SQL Queries','Reading and writing data with SQL.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='SQL Queries' LIMIT 1),'Which command retrieves data?','SELECT','PULL','GET','FETCH','A',1),
((SELECT id FROM exams WHERE title='SQL Queries' LIMIT 1),'Which command adds a new row?','PUT','APPEND','INSERT INTO','ADD ROW','C',1),
((SELECT id FROM exams WHERE title='SQL Queries' LIMIT 1),'Which function counts rows?','TOTAL()','COUNT()','SUM()','ROWS()','B',1),
((SELECT id FROM exams WHERE title='SQL Queries' LIMIT 1),'Which join returns only matching rows?','CROSS JOIN','INNER JOIN','FULL OUTER JOIN','LEFT JOIN','B',1),
((SELECT id FROM exams WHERE title='SQL Queries' LIMIT 1),'Which clause sorts results?','SORT BY','GROUP BY','ORDER BY','ARRANGE','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Networking Basics','How computers talk to each other.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Networking Basics' LIMIT 1),'Default port for HTTP?','25','80','21','443','B',1),
((SELECT id FROM exams WHERE title='Networking Basics' LIMIT 1),'Which device forwards packets between networks?','Repeater','Hub','Switch','Router','D',1),
((SELECT id FROM exams WHERE title='Networking Basics' LIMIT 1),'IP stands for…','Interface Port','Internet Protocol','Input Packet','Internal Process','B',1),
((SELECT id FROM exams WHERE title='Networking Basics' LIMIT 1),'DNS translates…','Domain names to IP addresses','Files to folders','IP addresses to MAC addresses','Passwords to hashes','A',1),
((SELECT id FROM exams WHERE title='Networking Basics' LIMIT 1),'HTTPS adds…','Encryption','Caching','Compression','Animation','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Computer Hardware & Software','Components, memory and number systems.',(SELECT id FROM subjects WHERE name='Computer Science'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Computer Hardware & Software' LIMIT 1),'Which part is the ''brain'' of a computer?','PSU','CPU','RAM','HDD','B',1),
((SELECT id FROM exams WHERE title='Computer Hardware & Software' LIMIT 1),'Which memory is volatile?','HDD','ROM','SSD','RAM','D',1),
((SELECT id FROM exams WHERE title='Computer Hardware & Software' LIMIT 1),'1 byte equals…','16 bits','8 bits','4 bits','10 bits','B',1),
((SELECT id FROM exams WHERE title='Computer Hardware & Software' LIMIT 1),'Which of these is an operating system?','MySQL','Python','Photoshop','Linux','D',1),
((SELECT id FROM exams WHERE title='Computer Hardware & Software' LIMIT 1),'Binary 101 equals decimal…','7','3','5','6','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Vocabulary: Synonyms','Words with similar meanings.',(SELECT id FROM subjects WHERE name='English'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Vocabulary: Synonyms' LIMIT 1),'Synonym of ''happy''','slow','tired','angry','joyful','D',1),
((SELECT id FROM exams WHERE title='Vocabulary: Synonyms' LIMIT 1),'Synonym of ''big''','large','quiet','tiny','narrow','A',1),
((SELECT id FROM exams WHERE title='Vocabulary: Synonyms' LIMIT 1),'Synonym of ''begin''','wait','start','finish','stop','B',1),
((SELECT id FROM exams WHERE title='Vocabulary: Synonyms' LIMIT 1),'Synonym of ''quick''','rare','heavy','late','fast','D',1),
((SELECT id FROM exams WHERE title='Vocabulary: Synonyms' LIMIT 1),'Synonym of ''difficult''','hard','easy','soft','simple','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Antonyms Challenge','Words with opposite meanings.',(SELECT id FROM subjects WHERE name='English'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Antonyms Challenge' LIMIT 1),'Opposite of ''ancient''','modern','historic','old','aged','A',1),
((SELECT id FROM exams WHERE title='Antonyms Challenge' LIMIT 1),'Opposite of ''generous''','selfish','rich','kind','giving','A',1),
((SELECT id FROM exams WHERE title='Antonyms Challenge' LIMIT 1),'Opposite of ''expand''','stretch','shrink','grow','widen','B',1),
((SELECT id FROM exams WHERE title='Antonyms Challenge' LIMIT 1),'Opposite of ''victory''','defeat','win','triumph','success','A',1),
((SELECT id FROM exams WHERE title='Antonyms Challenge' LIMIT 1),'Opposite of ''brave''','heroic','cowardly','fearless','bold','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Punctuation & Spelling','Common spelling and punctuation rules.',(SELECT id FROM subjects WHERE name='English'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Punctuation & Spelling' LIMIT 1),'Which spelling is correct?','necessary','necesary','necessery','neccessary','A',1),
((SELECT id FROM exams WHERE title='Punctuation & Spelling' LIMIT 1),'Which spelling is correct?','seperate','separate','seprate','separete','B',1),
((SELECT id FROM exams WHERE title='Punctuation & Spelling' LIMIT 1),'Which sentence is correct?','It''s'' raining today.','Its raining today.','It''s raining today.','Its'' raining today.','C',1),
((SELECT id FROM exams WHERE title='Punctuation & Spelling' LIMIT 1),'Which shows possession for ONE dog?','the dog''s bone','the dogs bone','the dog is bone','the dogs'' bone','A',1),
((SELECT id FROM exams WHERE title='Punctuation & Spelling' LIMIT 1),'Which mark ends a direct question?','Full stop','Comma','Colon','Question mark','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Parts of Speech','Nouns, verbs, adjectives and more.',(SELECT id FROM subjects WHERE name='English'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Parts of Speech' LIMIT 1),'In ''Birds sing loudly'', which word is the verb?','Birds','sing','loudly','None of them','B',1),
((SELECT id FROM exams WHERE title='Parts of Speech' LIMIT 1),'In ''a red car'', which word is the adjective?','None of them','red','car','a','B',1),
((SELECT id FROM exams WHERE title='Parts of Speech' LIMIT 1),'In ''She ran quickly'', which word is the adverb?','ran','None of them','She','quickly','D',1),
((SELECT id FROM exams WHERE title='Parts of Speech' LIMIT 1),'Which word is a pronoun?','green','run','they','table','C',1),
((SELECT id FROM exams WHERE title='Parts of Speech' LIMIT 1),'Which word is a conjunction?','happy','jump','under','and','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Energy & Work','Energy, power and work.',(SELECT id FROM subjects WHERE name='Physics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Energy & Work' LIMIT 1),'The SI unit of energy is the…','newton','watt','joule','pascal','C',1),
((SELECT id FROM exams WHERE title='Energy & Work' LIMIT 1),'The SI unit of power is the…','watt','volt','joule','ohm','A',1),
((SELECT id FROM exams WHERE title='Energy & Work' LIMIT 1),'Kinetic energy equals…','mgh','½mv²','mv','ma','B',1),
((SELECT id FROM exams WHERE title='Energy & Work' LIMIT 1),'Energy cannot be created or destroyed. This is the law of…','gravitation','Ohm','conservation of energy','inertia','C',1),
((SELECT id FROM exams WHERE title='Energy & Work' LIMIT 1),'Work done equals…','force + distance','mass × speed','force ÷ distance','force × distance','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Electricity Basics','Current, voltage and circuits.',(SELECT id FROM subjects WHERE name='Physics'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Electricity Basics' LIMIT 1),'The unit of electric current is the…','watt','ampere','volt','ohm','B',1),
((SELECT id FROM exams WHERE title='Electricity Basics' LIMIT 1),'Ohm''s law states…','R = VI','V = I/R','V = IR','I = VR','C',1),
((SELECT id FROM exams WHERE title='Electricity Basics' LIMIT 1),'The unit of resistance is the…','farad','joule','ampere','ohm','D',1),
((SELECT id FROM exams WHERE title='Electricity Basics' LIMIT 1),'Which material is a good conductor?','wood','copper','rubber','glass','B',1),
((SELECT id FROM exams WHERE title='Electricity Basics' LIMIT 1),'In a series circuit, current has…','one path','no path','several paths','only AC','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Waves & Sound','Properties of waves, sound and light.',(SELECT id FROM subjects WHERE name='Physics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Waves & Sound' LIMIT 1),'Sound cannot travel through a…','liquid','gas','vacuum','solid','C',1),
((SELECT id FROM exams WHERE title='Waves & Sound' LIMIT 1),'The unit of frequency is the…','hertz','decibel','metre','newton','A',1),
((SELECT id FROM exams WHERE title='Waves & Sound' LIMIT 1),'Speed of sound in air is about…','300,000,000 m/s','3,000 m/s','343 m/s','3 m/s','C',1),
((SELECT id FROM exams WHERE title='Waves & Sound' LIMIT 1),'The speed of light is about…','3,000 km/s','300,000 km/s','30,000 km/h','340 m/s','B',1),
((SELECT id FROM exams WHERE title='Waves & Sound' LIMIT 1),'Loudness is measured in…','newtons','hertz','decibels','joules','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Motion & Speed','Speed, velocity and acceleration.',(SELECT id FROM subjects WHERE name='Physics'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Motion & Speed' LIMIT 1),'Speed equals…','distance ÷ time','time ÷ distance','mass ÷ time','distance × time','A',1),
((SELECT id FROM exams WHERE title='Motion & Speed' LIMIT 1),'A car travels 120 km in 2 hours. Its speed is…','122 km/h','60 km/h','240 km/h','30 km/h','B',1),
((SELECT id FROM exams WHERE title='Motion & Speed' LIMIT 1),'The unit of acceleration is…','m/s²','kg','m/s','N','A',1),
((SELECT id FROM exams WHERE title='Motion & Speed' LIMIT 1),'Gravity on Earth is about…','3.7 m/s²','9.8 m/s²','1.6 m/s²','98 m/s²','B',1),
((SELECT id FROM exams WHERE title='Motion & Speed' LIMIT 1),'Velocity differs from speed because it includes…','direction','colour','temperature','mass','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Periodic Table Basics','Elements, symbols and atomic structure.',(SELECT id FROM subjects WHERE name='Chemistry'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Periodic Table Basics' LIMIT 1),'Chemical symbol for gold?','Au','Go','Ag','Gd','A',1),
((SELECT id FROM exams WHERE title='Periodic Table Basics' LIMIT 1),'Chemical symbol for sodium?','N','Sd','So','Na','D',1),
((SELECT id FROM exams WHERE title='Periodic Table Basics' LIMIT 1),'The lightest element is…','oxygen','hydrogen','helium','lithium','B',1),
((SELECT id FROM exams WHERE title='Periodic Table Basics' LIMIT 1),'Which is a noble gas?','oxygen','nitrogen','neon','chlorine','C',1),
((SELECT id FROM exams WHERE title='Periodic Table Basics' LIMIT 1),'The atomic number is the number of…','electrons plus neutrons','neutrons','protons','molecules','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Acids, Bases & pH','The pH scale and neutralisation.',(SELECT id FROM subjects WHERE name='Chemistry'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Acids, Bases & pH' LIMIT 1),'A neutral solution has a pH of…','1','0','14','7','D',1),
((SELECT id FROM exams WHERE title='Acids, Bases & pH' LIMIT 1),'Lemon juice is…','salty','neutral','basic','acidic','D',1),
((SELECT id FROM exams WHERE title='Acids, Bases & pH' LIMIT 1),'Blue litmus paper turns red in…','pure water','acid','salt solution','base','B',1),
((SELECT id FROM exams WHERE title='Acids, Bases & pH' LIMIT 1),'NaOH is…','a base','a salt','a noble gas','an acid','A',1),
((SELECT id FROM exams WHERE title='Acids, Bases & pH' LIMIT 1),'Acid + base produces…','salt and water','salt and oxygen','carbon dioxide only','hydrogen and oxygen','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('States of Matter','Solids, liquids, gases and changes of state.',(SELECT id FROM subjects WHERE name='Chemistry'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='States of Matter' LIMIT 1),'Solid straight to gas is called…','sublimation','melting','condensation','freezing','A',1),
((SELECT id FROM exams WHERE title='States of Matter' LIMIT 1),'Water boils at…','0 °C','50 °C','373 °C','100 °C','D',1),
((SELECT id FROM exams WHERE title='States of Matter' LIMIT 1),'Gas to liquid is called…','condensation','sublimation','evaporation','melting','A',1),
((SELECT id FROM exams WHERE title='States of Matter' LIMIT 1),'Particles are most spread out in a…','solid','gas','block of ice','liquid','B',1),
((SELECT id FROM exams WHERE title='States of Matter' LIMIT 1),'Melting is a change from…','solid to liquid','gas to solid','liquid to gas','liquid to solid','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Chemical Formulas & Reactions','Formulas and everyday reactions.',(SELECT id FROM subjects WHERE name='Chemistry'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Chemical Formulas & Reactions' LIMIT 1),'The formula of water is…','OH','H2O2','H2O','HO2','C',1),
((SELECT id FROM exams WHERE title='Chemical Formulas & Reactions' LIMIT 1),'CO2 is…','carbon dioxide','carbon monoxide','methane','oxygen','A',1),
((SELECT id FROM exams WHERE title='Chemical Formulas & Reactions' LIMIT 1),'The formula of table salt is…','KCl','CaCO3','NaOH','NaCl','D',1),
((SELECT id FROM exams WHERE title='Chemical Formulas & Reactions' LIMIT 1),'Iron rusts by reacting with…','hydrogen only','helium','nitrogen','oxygen and water','D',1),
((SELECT id FROM exams WHERE title='Chemical Formulas & Reactions' LIMIT 1),'Plants take in which gas for photosynthesis?','carbon dioxide','nitrogen','oxygen','hydrogen','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Cells & Microscopy','Cell structure and function.',(SELECT id FROM subjects WHERE name='Biology'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Cells & Microscopy' LIMIT 1),'The basic unit of life is the…','atom','cell','organ','tissue','B',1),
((SELECT id FROM exams WHERE title='Cells & Microscopy' LIMIT 1),'Which part controls the cell''s activities?','vacuole','nucleus','cell wall','chloroplast','B',1),
((SELECT id FROM exams WHERE title='Cells & Microscopy' LIMIT 1),'The ''powerhouse of the cell'' is the…','chloroplast','ribosome','mitochondrion','nucleus','C',1),
((SELECT id FROM exams WHERE title='Cells & Microscopy' LIMIT 1),'Found in plant cells but not animal cells:','cell wall','mitochondria','cell membrane','nucleus','A',1),
((SELECT id FROM exams WHERE title='Cells & Microscopy' LIMIT 1),'Which instrument lets you see cells?','telescope','stethoscope','microscope','periscope','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Human Body Systems','Organs and body systems.',(SELECT id FROM subjects WHERE name='Biology'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Human Body Systems' LIMIT 1),'Which organ pumps blood?','heart','lungs','liver','kidney','A',1),
((SELECT id FROM exams WHERE title='Human Body Systems' LIMIT 1),'Gas exchange happens in the…','stomach','lungs','pancreas','brain','B',1),
((SELECT id FROM exams WHERE title='Human Body Systems' LIMIT 1),'An adult human has about how many bones?','106','206','306','412','B',1),
((SELECT id FROM exams WHERE title='Human Body Systems' LIMIT 1),'Digestion begins in the…','stomach','liver','small intestine','mouth','D',1),
((SELECT id FROM exams WHERE title='Human Body Systems' LIMIT 1),'The brain belongs to the…','digestive system','circulatory system','nervous system','skeletal system','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Genetics & Evolution Intro','DNA, genes and natural selection.',(SELECT id FROM subjects WHERE name='Biology'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Genetics & Evolution Intro' LIMIT 1),'DNA stands for…','double nucleic acid','deoxyribose nitrate','dinucleic acid','deoxyribonucleic acid','D',1),
((SELECT id FROM exams WHERE title='Genetics & Evolution Intro' LIMIT 1),'Humans normally have how many chromosomes?','48','44','23','46','D',1),
((SELECT id FROM exams WHERE title='Genetics & Evolution Intro' LIMIT 1),'Who is the ''father of genetics''?','Charles Darwin','Louis Pasteur','Isaac Newton','Gregor Mendel','D',1),
((SELECT id FROM exams WHERE title='Genetics & Evolution Intro' LIMIT 1),'Natural selection was proposed by…','Galileo','Charles Darwin','Louis Pasteur','Gregor Mendel','B',1),
((SELECT id FROM exams WHERE title='Genetics & Evolution Intro' LIMIT 1),'A gene is a segment of…','DNA','lipid','starch','protein','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Ecology & Plants','Photosynthesis and food chains.',(SELECT id FROM subjects WHERE name='Biology'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Ecology & Plants' LIMIT 1),'Plants make food by…','fermentation','digestion','photosynthesis','respiration','C',1),
((SELECT id FROM exams WHERE title='Ecology & Plants' LIMIT 1),'The green pigment in leaves is…','haemoglobin','keratin','chlorophyll','melanin','C',1),
((SELECT id FROM exams WHERE title='Ecology & Plants' LIMIT 1),'Which is a producer in a food chain?','snake','eagle','grass','lion','C',1),
((SELECT id FROM exams WHERE title='Ecology & Plants' LIMIT 1),'Animals that eat only plants are…','carnivores','herbivores','omnivores','decomposers','B',1),
((SELECT id FROM exams WHERE title='Ecology & Plants' LIMIT 1),'Roots mainly…','make seeds','capture light','absorb water and minerals','produce pollen','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Ancient Civilizations','Egypt, Greece, Rome and Mesopotamia.',(SELECT id FROM subjects WHERE name='History'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Ancient Civilizations' LIMIT 1),'The Pyramids of Giza were built by the ancient…','Romans','Egyptians','Greeks','Aztecs','B',1),
((SELECT id FROM exams WHERE title='Ancient Civilizations' LIMIT 1),'Democracy began in ancient…','Sparta','Babylon','Rome','Athens','D',1),
((SELECT id FROM exams WHERE title='Ancient Civilizations' LIMIT 1),'The capital of the Roman Empire was…','Rome','Athens','Alexandria','Carthage','A',1),
((SELECT id FROM exams WHERE title='Ancient Civilizations' LIMIT 1),'Mesopotamians wrote in…','cuneiform','runes','hieroglyphs','Latin script','A',1),
((SELECT id FROM exams WHERE title='Ancient Civilizations' LIMIT 1),'The Great Wall was built in…','India','Japan','Egypt','China','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('World Wars','Key dates and events of the 20th century.',(SELECT id FROM subjects WHERE name='History'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='World Wars' LIMIT 1),'World War I began in…','1914','1939','1916','1912','A',1),
((SELECT id FROM exams WHERE title='World Wars' LIMIT 1),'World War II ended in…','1944','1945','1949','1939','B',1),
((SELECT id FROM exams WHERE title='World Wars' LIMIT 1),'The Berlin Wall fell in…','1989','1991','1975','1961','A',1),
((SELECT id FROM exams WHERE title='World Wars' LIMIT 1),'The League of Nations was created after…','the Cold War','the Napoleonic Wars','World War I','World War II','C',1),
((SELECT id FROM exams WHERE title='World Wars' LIMIT 1),'Which treaty ended WWI with Germany?','Treaty of Versailles','Treaty of Paris','Treaty of Rome','Treaty of Vienna','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Renaissance & Exploration','Art, science and voyages of discovery.',(SELECT id FROM subjects WHERE name='History'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Renaissance & Exploration' LIMIT 1),'Who painted the Mona Lisa?','Botticelli','Raphael','Leonardo da Vinci','Michelangelo','C',1),
((SELECT id FROM exams WHERE title='Renaissance & Exploration' LIMIT 1),'Columbus reached the Americas in…','1453','1607','1492','1519','C',1),
((SELECT id FROM exams WHERE title='Renaissance & Exploration' LIMIT 1),'Who introduced movable-type printing to Europe?','Martin Luther','Galileo','Marco Polo','Johannes Gutenberg','D',1),
((SELECT id FROM exams WHERE title='Renaissance & Exploration' LIMIT 1),'The first voyage around the world was the…','Magellan–Elcano expedition','Vasco da Gama voyage','Cook expedition','Columbus expedition','A',1),
((SELECT id FROM exams WHERE title='Renaissance & Exploration' LIMIT 1),'The Renaissance began in…','Spain','Italy','England','Germany','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Balkan Basics: History & Capitals','Albania, Kosovo and the region.',(SELECT id FROM subjects WHERE name='History'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Balkan Basics: History & Capitals' LIMIT 1),'Kosovo declared independence in…','2012','1999','2004','2008','D',1),
((SELECT id FROM exams WHERE title='Balkan Basics: History & Capitals' LIMIT 1),'Skanderbeg is a national hero of…','Greece','Serbia','Bulgaria','Albania','D',1),
((SELECT id FROM exams WHERE title='Balkan Basics: History & Capitals' LIMIT 1),'Albania declared independence in…','1939','1912','1918','1878','B',1),
((SELECT id FROM exams WHERE title='Balkan Basics: History & Capitals' LIMIT 1),'The capital of Kosovo is…','Gjakova','Prizren','Peja','Pristina','D',1),
((SELECT id FROM exams WHERE title='Balkan Basics: History & Capitals' LIMIT 1),'The capital of Albania is…','Shkodër','Vlorë','Tirana','Durrës','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('World Capitals','Match countries with their capitals.',(SELECT id FROM subjects WHERE name='Geography'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='World Capitals' LIMIT 1),'Capital of France?','Nice','Lyon','Paris','Marseille','C',1),
((SELECT id FROM exams WHERE title='World Capitals' LIMIT 1),'Capital of Japan?','Tokyo','Osaka','Nagoya','Kyoto','A',1),
((SELECT id FROM exams WHERE title='World Capitals' LIMIT 1),'Capital of Australia?','Melbourne','Canberra','Sydney','Perth','B',1),
((SELECT id FROM exams WHERE title='World Capitals' LIMIT 1),'Capital of Canada?','Ottawa','Toronto','Montreal','Vancouver','A',1),
((SELECT id FROM exams WHERE title='World Capitals' LIMIT 1),'Capital of Egypt?','Giza','Cairo','Alexandria','Luxor','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Continents & Oceans','The big picture of the planet.',(SELECT id FROM subjects WHERE name='Geography'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Continents & Oceans' LIMIT 1),'The largest continent is…','North America','Asia','Europe','Africa','B',1),
((SELECT id FROM exams WHERE title='Continents & Oceans' LIMIT 1),'The largest ocean is the…','Atlantic','Indian','Pacific','Arctic','C',1),
((SELECT id FROM exams WHERE title='Continents & Oceans' LIMIT 1),'How many continents are there (usual count)?','5','6','8','7','D',1),
((SELECT id FROM exams WHERE title='Continents & Oceans' LIMIT 1),'The Sahara desert is in…','Australia','South America','Africa','Asia','C',1),
((SELECT id FROM exams WHERE title='Continents & Oceans' LIMIT 1),'The smallest continent is…','Australia (Oceania)','Antarctica','Europe','South America','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Rivers, Mountains & Deserts','Natural landmarks.',(SELECT id FROM subjects WHERE name='Geography'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Rivers, Mountains & Deserts' LIMIT 1),'Which river flows through Egypt?','Rhine','Ganges','Danube','Nile','D',1),
((SELECT id FROM exams WHERE title='Rivers, Mountains & Deserts' LIMIT 1),'The highest mountain above sea level is…','Mount Everest','K2','Mont Blanc','Kilimanjaro','A',1),
((SELECT id FROM exams WHERE title='Rivers, Mountains & Deserts' LIMIT 1),'The Amazon rainforest is in…','South America','Australia','Africa','Asia','A',1),
((SELECT id FROM exams WHERE title='Rivers, Mountains & Deserts' LIMIT 1),'Which river flows through Vienna and Budapest?','Seine','Thames','Rhine','Danube','D',1),
((SELECT id FROM exams WHERE title='Rivers, Mountains & Deserts' LIMIT 1),'The largest hot desert is the…','Kalahari','Arabian','Sahara','Gobi','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Europe Geography','Countries and capitals of Europe.',(SELECT id FROM subjects WHERE name='Geography'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Europe Geography' LIMIT 1),'Capital of Spain?','Lisbon','Madrid','Barcelona','Seville','B',1),
((SELECT id FROM exams WHERE title='Europe Geography' LIMIT 1),'Capital of Germany?','Bonn','Munich','Berlin','Hamburg','C',1),
((SELECT id FROM exams WHERE title='Europe Geography' LIMIT 1),'Which country is shaped like a boot?','Spain','Italy','Portugal','Greece','B',1),
((SELECT id FROM exams WHERE title='Europe Geography' LIMIT 1),'Prague is the capital of…','Austria','Hungary','Poland','Czech Republic','D',1),
((SELECT id FROM exams WHERE title='Europe Geography' LIMIT 1),'Which country borders Kosovo?','Albania','Croatia','Greece','Romania','A',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Science Trivia','Space and nature quick-fire.',(SELECT id FROM subjects WHERE name='General Knowledge'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Science Trivia' LIMIT 1),'Which planet is closest to the Sun?','Venus','Earth','Mars','Mercury','D',1),
((SELECT id FROM exams WHERE title='Science Trivia' LIMIT 1),'Which is the largest planet?','Neptune','Jupiter','Saturn','Earth','B',1),
((SELECT id FROM exams WHERE title='Science Trivia' LIMIT 1),'Which gas do humans need to breathe?','hydrogen','nitrogen','helium','oxygen','D',1),
((SELECT id FROM exams WHERE title='Science Trivia' LIMIT 1),'Earth''s natural satellite is…','Phobos','the Moon','Mars','Venus','B',1),
((SELECT id FROM exams WHERE title='Science Trivia' LIMIT 1),'The ''Red Planet'' is…','Jupiter','Mercury','Mars','Venus','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Technology & Inventions','People and ideas behind modern tech.',(SELECT id FROM subjects WHERE name='General Knowledge'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Technology & Inventions' LIMIT 1),'Who invented the telephone?','Thomas Edison','Guglielmo Marconi','Nikola Tesla','Alexander Graham Bell','D',1),
((SELECT id FROM exams WHERE title='Technology & Inventions' LIMIT 1),'Who invented the World Wide Web?','Linus Torvalds','Bill Gates','Steve Jobs','Tim Berners-Lee','D',1),
((SELECT id FROM exams WHERE title='Technology & Inventions' LIMIT 1),'Who developed the practical light bulb?','Thomas Edison','Alexander Bell','Henry Ford','Isaac Newton','A',1),
((SELECT id FROM exams WHERE title='Technology & Inventions' LIMIT 1),'USB stands for…','Universal Serial Bus','Universal System Bus','United Signal Base','Unified Serial Block','A',1),
((SELECT id FROM exams WHERE title='Technology & Inventions' LIMIT 1),'Ada Lovelace is remembered for work in…','vaccines','aviation','early computer programming','radio','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Sports & Olympics','Football, athletics and the Games.',(SELECT id FROM subjects WHERE name='General Knowledge'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Sports & Olympics' LIMIT 1),'How many players does a football team have on the pitch?','12','10','11','9','C',1),
((SELECT id FROM exams WHERE title='Sports & Olympics' LIMIT 1),'The Olympic Games are held every…','3 years','5 years','4 years','2 years','C',1),
((SELECT id FROM exams WHERE title='Sports & Olympics' LIMIT 1),'How many rings are on the Olympic flag?','7','4','5','6','C',1),
((SELECT id FROM exams WHERE title='Sports & Olympics' LIMIT 1),'A marathon is about…','50 km','30 km','21 km','42 km','D',1),
((SELECT id FROM exams WHERE title='Sports & Olympics' LIMIT 1),'The 2022 FIFA World Cup was hosted by…','Germany','Russia','Qatar','Brazil','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Art, Music & Literature','Famous creators and works.',(SELECT id FROM subjects WHERE name='General Knowledge'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Art, Music & Literature' LIMIT 1),'Who wrote Romeo and Juliet?','Charles Dickens','Leo Tolstoy','William Shakespeare','Jane Austen','C',1),
((SELECT id FROM exams WHERE title='Art, Music & Literature' LIMIT 1),'Who painted The Starry Night?','Pablo Picasso','Vincent van Gogh','Salvador Dalí','Claude Monet','B',1),
((SELECT id FROM exams WHERE title='Art, Music & Literature' LIMIT 1),'Who composed the Fifth Symphony in C minor?','Mozart','Bach','Beethoven','Chopin','C',1),
((SELECT id FROM exams WHERE title='Art, Music & Literature' LIMIT 1),'A standard guitar has how many strings?','7','5','4','6','D',1),
((SELECT id FROM exams WHERE title='Art, Music & Literature' LIMIT 1),'Who wrote the novel 1984?','Ray Bradbury','Aldous Huxley','H. G. Wells','George Orwell','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Health & Everyday Life','Simple facts about staying healthy.',(SELECT id FROM subjects WHERE name='General Knowledge'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Health & Everyday Life' LIMIT 1),'Which vitamin does sunlight help the body make?','Vitamin D','Vitamin C','Vitamin A','Vitamin K','A',1),
((SELECT id FROM exams WHERE title='Health & Everyday Life' LIMIT 1),'Which organs filter the blood?','lungs','stomach','heart','kidneys','D',1),
((SELECT id FROM exams WHERE title='Health & Everyday Life' LIMIT 1),'Which food is a good source of protein?','eggs','olive oil','apples','rice','A',1),
((SELECT id FROM exams WHERE title='Health & Everyday Life' LIMIT 1),'Washing hands helps prevent…','tooth decay','the spread of germs','sunburn','hair loss','B',1),
((SELECT id FROM exams WHERE title='Health & Everyday Life' LIMIT 1),'Adults are generally advised to sleep about…','10–12 hours','5 hours or fewer','3–4 hours','7–9 hours','D',1);

-- ---------- add_quizzes_2.sql ----------
-- Examly: 11 more quizzes, each in a NEW subject (5 questions each).
-- Import via phpMyAdmin: select the `examly` database -> Import. Safe to re-run (removes these 11 titles first).
USE examly;
DELETE FROM exams WHERE title IN ('Solar System & Stars','Economics Basics','Climate & Environment','Music Theory Basics','Colour, Form & Design','Business Studies Essentials','Introduction to Psychology','Philosophy Starter','Nutrition & Healthy Eating','Civics & Government','Artificial Intelligence Basics');
INSERT IGNORE INTO subjects (name, description) VALUES ('Astronomy','Planets, stars and space exploration'), ('Economics','Supply, demand and the economy'), ('Environmental Science','Climate, energy and conservation'), ('Music','Notes, rhythm and instruments'), ('Art & Design','Drawing, painting and design principles'), ('Business Studies','Enterprise, marketing and finance'), ('Psychology','Mind, behaviour and learning'), ('Philosophy','Big questions and great thinkers'), ('Nutrition','Food groups and healthy habits'), ('Civics','How societies are governed'), ('Artificial Intelligence','Machine learning and smart software');
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Solar System & Stars','The Sun, planets and the Moon landing.',(SELECT id FROM subjects WHERE name='Astronomy'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Solar System & Stars' LIMIT 1),'Which star is at the centre of our solar system?','The Sun','The Moon','Polaris','Sirius','A',1),
((SELECT id FROM exams WHERE title='Solar System & Stars' LIMIT 1),'Which planet is best known for its rings?','Mars','Mercury','Saturn','Venus','C',1),
((SELECT id FROM exams WHERE title='Solar System & Stars' LIMIT 1),'A light-year measures…','brightness','speed','time','distance','D',1),
((SELECT id FROM exams WHERE title='Solar System & Stars' LIMIT 1),'Earth is in which galaxy?','Whirlpool','Triangulum','Andromeda','The Milky Way','D',1),
((SELECT id FROM exams WHERE title='Solar System & Stars' LIMIT 1),'Who was the first person to walk on the Moon?','Yuri Gagarin','Buzz Aldrin','Neil Armstrong','John Glenn','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Economics Basics','Core ideas of how markets work.',(SELECT id FROM subjects WHERE name='Economics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Economics Basics' LIMIT 1),'The law of demand says that as price rises…','quantity demanded rises','demand is unaffected','quantity demanded falls','supply disappears','C',1),
((SELECT id FROM exams WHERE title='Economics Basics' LIMIT 1),'Inflation means…','a fall in taxes','a rise in jobs','a general rise in prices','a general fall in prices','C',1),
((SELECT id FROM exams WHERE title='Economics Basics' LIMIT 1),'GDP measures…','government debt','the total value of goods and services produced','only exports','the population','B',1),
((SELECT id FROM exams WHERE title='Economics Basics' LIMIT 1),'Scarcity means…','there are too many goods','resources are limited but wants are unlimited','prices are low','taxes are high','B',1),
((SELECT id FROM exams WHERE title='Economics Basics' LIMIT 1),'A market with only one seller is a…','oligopoly','duopoly','monopoly','perfect competition','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Climate & Environment','Greenhouse gases, renewables and recycling.',(SELECT id FROM subjects WHERE name='Environmental Science'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Climate & Environment' LIMIT 1),'Which is a greenhouse gas?','Argon','Nitrogen','Carbon dioxide','Helium','C',1),
((SELECT id FROM exams WHERE title='Climate & Environment' LIMIT 1),'Which is a renewable energy source?','Solar power','Oil','Natural gas','Coal','A',1),
((SELECT id FROM exams WHERE title='Climate & Environment' LIMIT 1),'The ozone layer protects us from…','infrared light','radio waves','ultraviolet radiation','sound waves','C',1),
((SELECT id FROM exams WHERE title='Climate & Environment' LIMIT 1),'Recycling helps by…','burning more fuel','removing forests','increasing landfill','reducing waste and resource use','D',1),
((SELECT id FROM exams WHERE title='Climate & Environment' LIMIT 1),'Deforestation is…','ocean pollution','the clearing of forests','the planting of forests','a type of recycling','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Music Theory Basics','Beginner music theory.',(SELECT id FROM subjects WHERE name='Music'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Music Theory Basics' LIMIT 1),'How many letter names (A–G) does Western music use for notes?','8','5','12','7','D',1),
((SELECT id FROM exams WHERE title='Music Theory Basics' LIMIT 1),'Tempo describes…','the volume','the key','the pitch','the speed of the music','D',1),
((SELECT id FROM exams WHERE title='Music Theory Basics' LIMIT 1),'The musical term ''forte'' means…','soft','slow','fast','loud','D',1),
((SELECT id FROM exams WHERE title='Music Theory Basics' LIMIT 1),'A violin belongs to which instrument family?','Brass','Strings','Percussion','Woodwind','B',1),
((SELECT id FROM exams WHERE title='Music Theory Basics' LIMIT 1),'How many beats are in a bar of 4/4 time?','3','2','6','4','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Colour, Form & Design','Colour theory and basic art terms.',(SELECT id FROM subjects WHERE name='Art & Design'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Colour, Form & Design' LIMIT 1),'The traditional primary colours of paint are…','orange, green, purple','red, green, blue','cyan, magenta, green','red, yellow, blue','D',1),
((SELECT id FROM exams WHERE title='Colour, Form & Design' LIMIT 1),'Mixing blue and yellow paint gives…','purple','green','brown','orange','B',1),
((SELECT id FROM exams WHERE title='Colour, Form & Design' LIMIT 1),'Which is a warm colour?','Blue','Green','Red','Purple','C',1),
((SELECT id FROM exams WHERE title='Colour, Form & Design' LIMIT 1),'A sculpture is…','a printing method','a type of music','three-dimensional art','art made only on paper','C',1),
((SELECT id FROM exams WHERE title='Colour, Form & Design' LIMIT 1),'Perspective in drawing creates…','sound','speed','only colour','a sense of depth','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Business Studies Essentials','Starting and running a business.',(SELECT id FROM subjects WHERE name='Business Studies'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Business Studies Essentials' LIMIT 1),'Profit is calculated as…','revenue + costs','revenue − costs','revenue × costs','costs − revenue','B',1),
((SELECT id FROM exams WHERE title='Business Studies Essentials' LIMIT 1),'SME stands for…','state-managed enterprise','single market economy','simple money exchange','small and medium-sized enterprise','D',1),
((SELECT id FROM exams WHERE title='Business Studies Essentials' LIMIT 1),'Which is one of the 4 Ps of marketing?','Policy','Payroll','Price','Profit','C',1),
((SELECT id FROM exams WHERE title='Business Studies Essentials' LIMIT 1),'An entrepreneur is someone who…','only buys from shops','starts and runs a business','audits accounts only','regulates taxes','B',1),
((SELECT id FROM exams WHERE title='Business Studies Essentials' LIMIT 1),'A shareholder owns…','a tax record','a bank','a share of a company','a warehouse','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Introduction to Psychology','Famous names and key ideas.',(SELECT id FROM subjects WHERE name='Psychology'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Introduction to Psychology' LIMIT 1),'Who is known as the father of psychoanalysis?','B. F. Skinner','Ivan Pavlov','Sigmund Freud','Jean Piaget','C',1),
((SELECT id FROM exams WHERE title='Introduction to Psychology' LIMIT 1),'Pavlov is famous for…','the Big Five traits','classical conditioning','psychoanalysis','operant conditioning','B',1),
((SELECT id FROM exams WHERE title='Introduction to Psychology' LIMIT 1),'Which memory store holds information for a very short time?','Short-term memory','Long-term memory','Muscle memory','Cloud memory','A',1),
((SELECT id FROM exams WHERE title='Introduction to Psychology' LIMIT 1),'The base of Maslow''s hierarchy of needs is…','esteem','safety','self-actualisation','physiological needs','D',1),
((SELECT id FROM exams WHERE title='Introduction to Psychology' LIMIT 1),'Jean Piaget studied…','animal diets','personality quizzes','children''s cognitive development','dreams only','C',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Philosophy Starter','Classic philosophers and ideas.',(SELECT id FROM subjects WHERE name='Philosophy'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Philosophy Starter' LIMIT 1),'Who said ''I think, therefore I am''?','Friedrich Nietzsche','René Descartes','Plato','Immanuel Kant','B',1),
((SELECT id FROM exams WHERE title='Philosophy Starter' LIMIT 1),'Plato''s teacher was…','Socrates','Aristotle','David Hume','Immanuel Kant','A',1),
((SELECT id FROM exams WHERE title='Philosophy Starter' LIMIT 1),'Ethics is the study of…','stars','grammar','numbers','right and wrong','D',1),
((SELECT id FROM exams WHERE title='Philosophy Starter' LIMIT 1),'Who wrote ''Critique of Pure Reason''?','John Stuart Mill','John Locke','David Hume','Immanuel Kant','D',1),
((SELECT id FROM exams WHERE title='Philosophy Starter' LIMIT 1),'Logic is the study of…','plant growth','correct reasoning','musical notes','ocean tides','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Nutrition & Healthy Eating','Nutrients and what they do.',(SELECT id FROM subjects WHERE name='Nutrition'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Nutrition & Healthy Eating' LIMIT 1),'Which nutrient is the body''s main source of energy?','Minerals','Water','Vitamins','Carbohydrates','D',1),
((SELECT id FROM exams WHERE title='Nutrition & Healthy Eating' LIMIT 1),'Which food is rich in vitamin C?','Butter','Cheese','Bread','Oranges','D',1),
((SELECT id FROM exams WHERE title='Nutrition & Healthy Eating' LIMIT 1),'Calcium is important for…','hair colour','eyesight','strong bones','digesting fat','C',1),
((SELECT id FROM exams WHERE title='Nutrition & Healthy Eating' LIMIT 1),'Protein is mainly used for…','building and repairing body tissue','cooling the body','making bones transparent','storing sunlight','A',1),
((SELECT id FROM exams WHERE title='Nutrition & Healthy Eating' LIMIT 1),'Dietary fibre helps…','vision','blood clotting','bone growth','digestion','D',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Civics & Government','Democracy, constitutions and institutions.',(SELECT id FROM subjects WHERE name='Civics'),(SELECT id FROM users WHERE email='teacher2@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Civics & Government' LIMIT 1),'Democracy means rule by…','one ruler','the wealthy','the people','the army','C',1),
((SELECT id FROM exams WHERE title='Civics & Government' LIMIT 1),'The three branches of government are…','royal, church, trade','local, regional, global','legislative, executive, judicial','military, police, courts','C',1),
((SELECT id FROM exams WHERE title='Civics & Government' LIMIT 1),'A constitution is…','a trade treaty','a school timetable','a tax form','the fundamental law of a state','D',1),
((SELECT id FROM exams WHERE title='Civics & Government' LIMIT 1),'In most democracies the voting age is…','21','18','16','25','B',1),
((SELECT id FROM exams WHERE title='Civics & Government' LIMIT 1),'The United Nations headquarters is in…','London','New York','Geneva','Paris','B',1);
INSERT INTO exams (title,description,subject_id,teacher_id,duration_minutes,pass_mark,status) VALUES ('Artificial Intelligence Basics','AI terms in plain language.',(SELECT id FROM subjects WHERE name='Artificial Intelligence'),(SELECT id FROM users WHERE email='teacher1@examly.test'),10,50,'published');
INSERT INTO questions (exam_id,question_text,option_a,option_b,option_c,option_d,correct_option,marks) VALUES
((SELECT id FROM exams WHERE title='Artificial Intelligence Basics' LIMIT 1),'AI stands for…','artificial intelligence','automated internet','advanced input','analog interface','A',1),
((SELECT id FROM exams WHERE title='Artificial Intelligence Basics' LIMIT 1),'Machine learning is…','a type of hardware','a programming language','algorithms that learn patterns from data','only hand-written rules','C',1),
((SELECT id FROM exams WHERE title='Artificial Intelligence Basics' LIMIT 1),'A chatbot is software that…','draws only charts','repairs computers','stores passwords','simulates conversation with users','D',1),
((SELECT id FROM exams WHERE title='Artificial Intelligence Basics' LIMIT 1),'Training data is…','a type of hardware','the final answer only','examples used to teach a model','code comments','C',1),
((SELECT id FROM exams WHERE title='Artificial Intelligence Basics' LIMIT 1),'The Turing Test checks whether a machine can…','imitate human conversation','save battery','store lots of data','run fast','A',1);
