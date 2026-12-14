-- Mailing System: Queries and Stored Procedure
-- Run tables_and_data.sql first.
-- Database: MySQL / MariaDB (the source schema uses MySQL syntax).

USE mailing_system;

-- =====================================================================
-- 10 CORE QUERIES + BONUS ATOMIC TRANSACTION
-- =====================================================================

-- 1. Inbox of a user: sender name, subject, time - newest first (JOIN)
SELECT e.email_id, u.name AS sender_name, e.subject, e.sent_at, r.recipient_type, r.is_read
FROM Recipient r
JOIN Email e ON r.email_id = e.email_id
JOIN Users u ON e.sender_id = u.user_id
WHERE r.user_id = 1
ORDER BY e.sent_at DESC;

-- 2. Unread email count per user (GROUP BY)
SELECT u.user_id, u.name, COUNT(*) AS unread_count
FROM Recipient r
JOIN Users u ON r.user_id = u.user_id
WHERE r.is_read = FALSE
GROUP BY u.user_id, u.name;

-- 3. Number of emails sent by each user
SELECT u.user_id, u.name, COUNT(e.email_id) AS sent_count
FROM Users u
LEFT JOIN Email e ON u.user_id = e.sender_id
GROUP BY u.user_id, u.name;

-- 4. Users who received more than 3 emails (HAVING)
SELECT u.user_id, u.name, COUNT(*) AS received_count
FROM Recipient r
JOIN Users u ON r.user_id = u.user_id
GROUP BY u.user_id, u.name
HAVING COUNT(*) > 3;

-- 5. Emails sent to more than one recipient (GROUP BY on Recipient)
SELECT email_id, COUNT(*) AS recipient_count
FROM Recipient
GROUP BY email_id
HAVING COUNT(*) > 1;

-- 6. Users who never sent an email (LEFT JOIN ... IS NULL)
SELECT u.user_id, u.name, u.email_address
FROM Users u
LEFT JOIN Email e ON u.user_id = e.sender_id
WHERE e.sender_id IS NULL;

-- 7. Emails with more recipients than the average (subquery)
SELECT email_id, COUNT(*) AS recipient_count
FROM Recipient
GROUP BY email_id
HAVING COUNT(*) > (
    SELECT AVG(recipient_count)
    FROM (
        SELECT COUNT(*) AS recipient_count
        FROM Recipient
        GROUP BY email_id
    ) AS recipient_counts
);

-- 8. Search emails by subject keyword (LIKE)
SELECT email_id, subject, sent_at
FROM Email
WHERE subject LIKE '%report%';

-- 9. Mark an email as read for one user (UPDATE)
UPDATE Recipient
SET is_read = TRUE
WHERE email_id = 101 AND user_id = 1;

-- 10. CREATE VIEW vw_inbox that hides BCC recipients
CREATE VIEW vw_inbox AS
SELECT r.user_id, e.email_id, u.name AS sender_name, u.email_address AS sender_email,
       e.subject, e.body, e.sent_at, r.recipient_type, r.is_read
FROM Recipient r
JOIN Email e ON r.email_id = e.email_id
JOIN Users u ON e.sender_id = u.user_id
WHERE r.recipient_type <> 'BCC';

-- Bonus: Send an email in one transaction (insert email + recipients, ROLLBACK on error)
DELIMITER //
CREATE PROCEDURE SendEmail(
    IN p_email_id INT,
    IN p_sender_id INT,
    IN p_subject VARCHAR(255),
    IN p_body TEXT,
    IN p_to_user_id INT,
    IN p_cc_user_id INT,
    IN p_bcc_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    INSERT INTO Email (email_id, sender_id, subject, body, sent_at)
    VALUES (p_email_id, p_sender_id, p_subject, p_body, NOW());

    INSERT INTO Recipient (email_id, user_id, recipient_type, is_read)
    VALUES (p_email_id, p_to_user_id, 'TO', FALSE);

    IF p_cc_user_id IS NOT NULL THEN
        INSERT INTO Recipient (email_id, user_id, recipient_type, is_read)
        VALUES (p_email_id, p_cc_user_id, 'CC', FALSE);
    END IF;

    IF p_bcc_user_id IS NOT NULL THEN
        INSERT INTO Recipient (email_id, user_id, recipient_type, is_read)
        VALUES (p_email_id, p_bcc_user_id, 'BCC', FALSE);
    END IF;

    COMMIT;
END//
DELIMITER ;

CALL SendEmail(107, 1, 'Quarterly update', 'Quarterly project update attached.', 2, 3, 4);
