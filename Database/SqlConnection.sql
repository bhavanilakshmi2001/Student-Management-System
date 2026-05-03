
CREATE DATABASE IF NOT EXISTS student_management;
USE student_management;

-- Class Table
CREATE TABLE class (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

-- Section Table
CREATE TABLE section (
    id INT AUTO_INCREMENT PRIMARY KEY,
    class_id INT NOT NULL,
    name VARCHAR(50) NOT NULL,
    FOREIGN KEY (class_id) REFERENCES class(id)
);

CREATE TABLE IF NOT EXISTS teacher (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    class_id INT,
    section_id INT,
    doj DATE,
    image VARCHAR(255),
    status ENUM('pending','approve','reject') DEFAULT 'pending',
    FOREIGN KEY (class_id) REFERENCES class(id),
    FOREIGN KEY (section_id) REFERENCES section(id)
);


-- Student Table
CREATE TABLE student (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    class_id INT,
    section_id INT,
     dob DATE,
    address VARCHAR(255),
    phone VARCHAR(20),
	image VARCHAR(255),
    status ENUM('pending','approve','reject') DEFAULT 'pending',
    FOREIGN KEY (class_id) REFERENCES class(id),
    FOREIGN KEY (section_id) REFERENCES section(id)
);

-- Subject Table
CREATE TABLE subject (
    id INT AUTO_INCREMENT PRIMARY KEY,
    class_id INT,
    name VARCHAR(100),
	FOREIGN KEY (class_id) REFERENCES class(id)
);



-- Attendance Table
CREATE TABLE attendance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    subject_id INT,
    total_classes INT DEFAULT 0,
    attended_classes INT DEFAULT 0,
    FOREIGN KEY (student_id) REFERENCES student(id),
    FOREIGN KEY (subject_id) REFERENCES subject(id)
);

-- Study Materials Table
CREATE TABLE materials (
    id INT AUTO_INCREMENT PRIMARY KEY,
    subject_id INT,
    title VARCHAR(150),
    file_path VARCHAR(255),
    uploaded_by INT,
    uploaded_on DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subject(id),
    FOREIGN KEY (uploaded_by) REFERENCES teacher(id)
);

-- Circulars Table
CREATE TABLE circulars (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200),
    content TEXT,
    date_posted DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Events Table
CREATE TABLE events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150),
    description TEXT,
    event_date DATE,
    type ENUM('event') DEFAULT 'event'
);

-- Exam Schedule Table
CREATE TABLE exam_schedule (
    id INT AUTO_INCREMENT PRIMARY KEY,
    class_id INT,
    subject VARCHAR(150),
    exam_date DATE,
    exam_time VARCHAR(50),
    exam_name VARCHAR(100),
    FOREIGN KEY (class_id) REFERENCES class(id)
);
CREATE TABLE marks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    exam_id INT NOT NULL,
    marks INT,
    totalmarks INT default 100,
    FOREIGN KEY (student_id) REFERENCES student(id),
    FOREIGN KEY (subject_id) REFERENCES subject(id),
    FOREIGN KEY (exam_id) REFERENCES exam_schedule(id)
);


ALTER TABLE attendance ADD COLUMN attendance_date DATE;
ALTER TABLE attendance 
ADD COLUMN status ENUM('present', 'absent') DEFAULT 'present';

CREATE TABLE homework (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    subject_id INT NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    uploaded_by INT NOT NULL,
    uploaded_on DATETIME NOT NULL,
    FOREIGN KEY(subject_id) REFERENCES subject(id),
    FOREIGN KEY(uploaded_by) REFERENCES teacher(id)
);


