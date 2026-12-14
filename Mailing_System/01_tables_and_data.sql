-- Mailing System (Gmail / Outlook - Mini Version)
-- Normalized 1NF/3NF Schema with Composite Primary Key & CHECK Constraint

DROP DATABASE IF EXISTS mailing_system;
CREATE DATABASE mailing_system;
USE mailing_system;

-- 1. Users table
CREATE TABLE Users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email_address VARCHAR(255) NOT NULL UNIQUE
);

-- 2. Email table (stores each message once regardless of recipient count)
CREATE TABLE Email (
    email_id INT PRIMARY KEY,
    sender_id INT NOT NULL,
    subject VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_email_sender FOREIGN KEY (sender_id) REFERENCES Users(user_id)
);

-- 3. Recipient junction table (replaces comma-separated lists -> 1NF)
CREATE TABLE Recipient (
    email_id INT NOT NULL,
    user_id INT NOT NULL,
    recipient_type VARCHAR(3) NOT NULL CHECK (recipient_type IN ('TO', 'CC', 'BCC')),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (email_id, user_id),
    CONSTRAINT fk_recipient_email FOREIGN KEY (email_id) REFERENCES Email(email_id) ON DELETE CASCADE,
    CONSTRAINT fk_recipient_user FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- Sample Data
INSERT INTO Users (user_id, name, email_address) VALUES
(1, 'Aarav Sharma', 'aarav@mailbox.com'),
(2, 'Priya Patel',  'priya@mailbox.com'),
(3, 'Rohan Mehta',  'rohan@mailbox.com'),
(4, 'Nisha Verma',  'nisha@mailbox.com'),
(5, 'Kabir Singh',  'kabir@mailbox.com'),
(6, 'Ananya Rao',   'ananya@mailbox.com');

INSERT INTO Email (email_id, sender_id, subject, body, sent_at) VALUES
(101, 2, 'Project update - ready for review',
 'Hi Aarav,\n\nThe latest project update is ready for your review. I have added the final metrics and implementation notes to the shared workspace.\n\nPlease review it before tomorrow''s meeting.\n\nBest,\nPriya',
 '2026-12-14 18:42:00'),
(102, 3, 'Team lunch on Friday',
 'Hey team,\n\nWe are planning lunch this Friday at 1 PM. Please reply with your preferred restaurant so we can make a reservation.\n\nCheers,\nRohan',
 '2026-12-14 16:15:00'),
(103, 4, 'December budget report',
 'Hello Aarav,\n\nAttached is the December budget report with the revised forecast. The finance team has completed the reconciliation.\n\nRegards,\nNisha',
 '2026-12-14 11:30:00'),
(104, 5, 'Welcome to the new workspace',
 'Welcome aboard!\n\nYour workspace access is now active. You can find the onboarding guide and team resources in the shared folder.\n\nKabir',
 '2026-12-13 15:10:00'),
(105, 2, 'Design handoff notes',
 'Hi Aarav,\n\nThe design handoff notes are finalized. The latest components and interaction states are documented for the development team.\n\nThanks,\nPriya',
 '2026-12-12 09:25:00'),
(106, 1, 'Q4 Sprint Retrospective & Action Items',
 'Hi Priya & Rohan,\n\nThanks for wrapping up the Q4 release cleanly. Let''s sync tomorrow at 10 AM to finalize the backlog priorities.\n\nBest,\nAarav',
 '2026-12-14 19:05:00');

INSERT INTO Recipient (email_id, user_id, recipient_type, is_read) VALUES
(101, 1, 'TO',  FALSE),
(101, 3, 'CC',  TRUE),
(101, 4, 'BCC', FALSE),
(102, 1, 'TO',  TRUE),
(102, 2, 'TO',  FALSE),
(102, 4, 'CC',  FALSE),
(103, 1, 'TO',  FALSE),
(103, 5, 'CC',  TRUE),
(104, 1, 'TO',  TRUE),
(105, 1, 'TO',  FALSE),
(105, 6, 'CC',  TRUE),
(106, 2, 'TO',  FALSE),
(106, 3, 'CC',  TRUE),
(106, 5, 'BCC', FALSE);
