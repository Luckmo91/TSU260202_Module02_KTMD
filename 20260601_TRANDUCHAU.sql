CREATE DATABASE CSDL ;
CREATE TABLE Passengers (
passenger_id VARCHAR(5) PRIMARY KEY NOT NULL,
passenger_full_name VARCHAR(100) NOT NULL ,
passenger_email VARCHAR(100) NOT NULL ,
passenger_phone VARCHAR(15) NOT NULL ,
passenger_cccd VARCHAR(20) NOT NULL
);
CREATE TABLE Trains (
train_id VARCHAR(5) PRIMARY KEY NOT NULL ,
train_name VARCHAR(100) NOT NULL ,
train_type VARCHAR(10) NOT NULL ,
total_seats INT  NOT NULL
);
CREATE TABLE Tickets (
ticket_id VARCHAR(5) PRIMARY KEY NOT NULL ,
passenger_id VARCHAR(5) NOT NULL ,
FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id) ,
train_id VARCHAR(5) NOT NULL ,
FOREIGN KEY (train_id) REFERENCES Trains(train_id),
departure_date DATE NOT NULL ,
seat_number VARCHAR(10) NOT NULL ,
ticket_price DECIMAL (10,2) 
);

CREATE TABLE PaymentTransactions (
transaction_id VARCHAR(5) PRIMARY KEY NOT NULL ,
ticket_id VARCHAR(5) NOT NULL ,
FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id),
payment_method VARCHAR(50) NOT NULL ,
transaction_date DATE NOT NULL ,
amount DECIMAL(10,2) NOT NULL
);

INSERT INTO Passengers VALUES 
('P001' , 'Nguyen Van An' , 'an.nguyen@example.com' ,'0912345678' , '001234567890' ),
('P002' , 'Tran Thi Binh' , 'binh.tran@example.com' ,'0923456789' , '002345678901' ),
('P003' , 'Le Minh Chau' , 'chau.le@example.com' ,'0934567890' , '003456789012' ),
('P004' , 'Pham Quoc Dat' , 'dat.pham@example.com' ,'0945678901' , '004567890123' ),
('P005' , 'Vo Thanh Em' , 'em.vo@example.com' ,'0956789012' , '005678901234' );
INSERT INTO Trains VALUES 
('T001' , 'Tau Thong Nhat 1' , 'SE' ,500),
('T002' , 'Tau Thong Nhat 2' , 'TN' ,450),
('T003' , 'Tau Sai Gon - Hue' , 'SE' ,400),
('T004' , 'Tau Ha Noi - Lao Cai' , 'TN' ,350),
('T005' , 'Tau Da Nang Express' , 'SE' ,300);

INSERT INTO Tickets VALUES 
('TK001' , 'P001' , 'T001' ,'2025-06-10' , 'A01' , 850000 ),
('TK002' , 'P002' , 'T002' ,'2025-06-11' , 'B05' , 650000 ),
('TK003' , 'P003' , 'T003' ,'2025-06-12' , 'C10' , 650000 ),
('TK004' , 'P004' , 'T004' ,'2025-06-13' , 'D12' , 650000 ),
('TK005' , 'P005' , 'T005' ,'2025-06-14' , 'E08' , 650000 );

INSERT INTO PaymentTransactions VALUES 
('TR001' , 'TK001' , 'Credit Card' ,'2025-06-01' , 850000),
('TR002' , 'TK002' , 'Cash' ,'2025-06-02' , 650000 ),
('TR003' , 'TK003' , 'Bank Transfer' ,'2025-06-03' , 720000 ),
('TR004' , 'TK004' , 'E-Wallet' ,'2025-06-04' , 500000 ),
('TR005' , 'TK005' , 'Credit Card' ,'2025-06-05' , 900000 );

SET SQL_SAFE_UPDATES = 0 ; 
UPDATE Tickets SET ticket_price = ticket_price * 0.85 
WHERE departure_date < '2025-05-01' ;

DELETE FROM PaymentTransactions 
WHERE payment_method = 'E-Wallet' AND  amount < 200000 ;

-- Phần 2 truy vấn dữ liệu --
SELECT passenger_id , passenger_full_name  , passenger_email , passenger_phone 
FROM Passengers 
ORDER BY passenger_full_name  DESC ;

SELECT train_id , train_name , total_seats
FROM Trains
ORDER BY total_seats ASC ;

SELECT passenger_full_name , train_name , departure_date , seat_number 
FROM Tickets t
INNER JOIN Passengers p ON p.passenger_id = t.passenger_id
INNER JOIN Trains tr ON tr.train_id = t.train_id ; 

SELECT passenger_id , passenger_full_name , payment_method , amount
FROM   Tickets t
INNER JOIN Passengers p ON p.passenger_id = t.passenger_id
INNER JOIN PaymentTransactions pa ON pa.ticket_id = t.ticket_id ; 


SELECT * FROM Passengers  
ORDER BY passenger_full_name DESC  LIMIT 2,3 ;


SELECT pa.passenger_id , pa.passenger_full_name , COUNT(ticket_id)
FROM Passengers  pa
JOIN Tickets t ON t.passenger_id  = pa.passenger_id 
GROUP BY pa.passenger_id ,pa.passenger_full_name
HAVING COUNT(ticket_id) >= 3;

SELECT train_name , COUNT(ticket_id) AS total_ticket
FROM Trains tr
INNER JOIN Tickets t ON t.train_id = tr.train_id 
GROUP BY tr.train_name , tr.train_id
HAVING  COUNT(ticket_id) > 10 ;

SELECT p.passenger_id , p.passenger_full_name , t.train_id , t.ticket_price 
FROM Tickets t 
INNER JOIN Passengers p ON p.passenger_id = t.passenger_id
WHERE ticket_price > 2000000 ;

SELECT * FROM Passengers
WHERE passenger_full_name  LIKE "%Hoàng%" OR  passenger_email LIKE"%@gmail.com%"
ORDER BY  passenger_full_name ASC ;

SELECT train_id , train_name ,train_type , total_seats
FROM Trains
ORDER BY total_seats DESC  LIMIT 5 OFFSET 2 ; 

-- Phần 3  tạo View--

CREATE VIEW vw_UpcomingTrips AS 
SELECT p.passenger_full_name , tr.train_name , tr.total_seats , t.ticket_price ,  t.departure_date   
FROM Tickets t
INNER JOIN Passengers p ON p.passenger_id = t.passenger_id
INNER JOIN Trains tr ON tr.train_id = t.train_id 
WHERE departure_date  >  '2025-06-01' ;

CREATE VIEW vw_HighValueTickets  AS 
SELECT p.passenger_full_name , tr.train_name , t.seat_number , t.ticket_price  
FROM Tickets t
INNER JOIN Passengers p ON p.passenger_id = t.passenger_id
INNER JOIN Trains tr ON tr.train_id = t.train_id 
WHERE t.ticket_price > 500000 ;

-- Phần 4  tạo trigger--


DELIMITER //
CREATE TRIGGER tg_check_ticket_date
BEFORE INSERT ON Tickets 
FOR EACH ROW 
BEGIN 
IF departure_date < NOW()  
THEN SIGNAL SQLSTATE '45000'  SET MESSAGE_TEXT = "Ngày khởi hành không hợp lệ" ;
END IF ;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tg_update_seats
AFTER INSERT ON Tickets 
FOR EACH ROW 
BEGIN 
UPDATE Trains  SET total_seats = total_seats - 1
WHERE ticket_id =NEW.ticket_id ;
END //
DELIMITER ;


-- Phần 5  tạo procedure-

DELIMITER //
CREATE PROCEDURE  sp_add_passenger ()
BEGIN
INSERT INTO Passengers  (passenger_id , passenger_full_name, passenger_email, passenger_phone , passenger_cccd)
VALUES ();
END //
DELIMITER ;


DELIMITER //
CREATE PROCEDURE  sp_cancel_ticket ( IN  p_ticket_id VARCHAR(5) )
BEGIN
DECLARE v_log_id INT ;
SELECT ticket_id INTO v_log_id  
FROM Tickets
WHERE ticket_id = p_ticket_id LIMIT 1 ;
DELETE transaction_id , ticket_id , payment_method , transaction_date ,amount  FROM PaymentTransactions ;
END //
DELIMITER ;







