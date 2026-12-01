DROP DATABASE IF EXISTS ticketdesk;
CREATE DATABASE ticketdesk;
USE ticketdesk;

DROP TABLE IF EXISTS user_role;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS role;

CREATE TABLE role
(
    id BIGINT NOT NULL
    AUTO_INCREMENT,
    name   VARCHAR
    (100) NOT NULL UNIQUE,
    PRIMARY KEY
    (id)
);

CREATE TABLE users
    (
        user_id INT NOT NULL
        AUTO_INCREMENT,
    name          VARCHAR
        (255),
    email         VARCHAR
        (255) UNIQUE,
    mobile_number VARCHAR
        (20),
    pwd           VARCHAR
        (255),
    create_dt     VARCHAR
        (255),
    status        VARCHAR
        (50)  NOT NULL,
    role_id       BIGINT       NOT NULL,
    PRIMARY KEY
        (user_id),
    CONSTRAINT fk_users_role FOREIGN KEY
        (role_id) REFERENCES role
        (id)
);

CREATE TABLE error_logs
        (
            id VARCHAR(36) NOT NULL,
            exception_class VARCHAR(255),
            message TEXT,
            stack_trace LONGTEXT,
            request_uri VARCHAR(500),
            request_method VARCHAR(10),
            occurred_at DATETIME NOT NULL,
            PRIMARY KEY (id)
        );

        INSERT INTO role
            (name)
        VALUES
            ('admin'),
            ('employee'),
            ('agent');

CREATE TABLE IF NOT EXISTS tickets
(
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    title         VARCHAR(100) NOT NULL,
    description   TEXT         NOT NULL,
    category      VARCHAR(20)  NOT NULL,
    priority      VARCHAR(10)  NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'OPEN',
    requester_id  INT          NOT NULL,
    assignee_id   INT          NULL,
    resolved_at   DATETIME(6)  NULL,
    created_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at    DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
        ON UPDATE CURRENT_TIMESTAMP(6),
    version       BIGINT       NOT NULL DEFAULT 0,

    PRIMARY KEY (id),
    CONSTRAINT fk_tickets_requester
        FOREIGN KEY (requester_id) REFERENCES users (user_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_tickets_assignee
        FOREIGN KEY (assignee_id) REFERENCES users (user_id)
        ON DELETE SET NULL,
    CONSTRAINT chk_tickets_title_length
        CHECK (CHAR_LENGTH(TRIM(title)) BETWEEN 5 AND 100),
    CONSTRAINT chk_tickets_description_length
        CHECK (CHAR_LENGTH(TRIM(description)) >= 20),
    CONSTRAINT chk_tickets_category
        CHECK (BINARY category IN ('NETWORK', 'HARDWARE', 'SOFTWARE', 'ACCESS', 'OTHER')),
    CONSTRAINT chk_tickets_priority
        CHECK (BINARY priority IN ('LOW', 'MEDIUM', 'HIGH')),
    CONSTRAINT chk_tickets_status
        CHECK (BINARY status IN ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED')),
    CONSTRAINT chk_tickets_version
        CHECK (version >= 0),

    INDEX idx_tickets_status_created (status, created_at, id),
    INDEX idx_tickets_priority_created (priority, created_at, id),
    INDEX idx_tickets_assignee_status_created (assignee_id, status, created_at, id),
    INDEX idx_tickets_requester_created (requester_id, created_at, id),
    INDEX idx_tickets_resolved_at (resolved_at, assignee_id),
    FULLTEXT INDEX ft_tickets_title_description (title, description)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
CREATE TABLE IF NOT EXISTS assets
(
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    tag             VARCHAR(30)  NOT NULL,
    type            VARCHAR(20)  NOT NULL,
    model           VARCHAR(100) NOT NULL,
    assigned_to_id  INT          NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'IN_STOCK',
    purchased_at    DATE         NOT NULL,
    coverage_until  DATE         NULL,
    created_at      DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at      DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),
    CONSTRAINT uq_assets_tag UNIQUE (tag),
    CONSTRAINT fk_assets_assigned_to_user
        FOREIGN KEY (assigned_to_id) REFERENCES users (user_id)
        ON DELETE SET NULL,
    CONSTRAINT chk_assets_type
        CHECK (BINARY type IN ('LAPTOP', 'MONITOR', 'PHONE', 'KEYBOARD', 'DOCK', 'LICENSE')),
    CONSTRAINT chk_assets_status
        CHECK (BINARY status IN ('IN_USE', 'IN_STOCK', 'IN_REPAIR', 'RETIRED')),
    CONSTRAINT chk_assets_coverage_dates
        CHECK (coverage_until IS NULL OR coverage_until >= purchased_at),

    INDEX idx_assets_type_status (type, status, id),
    INDEX idx_assets_assigned_status (assigned_to_id, status, id),
    FULLTEXT INDEX ft_assets_tag_model (tag, model)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS ticket_assets
(
    ticket_id  BIGINT      NOT NULL,
    asset_id   BIGINT      NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (ticket_id, asset_id),
    CONSTRAINT fk_ticket_assets_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_ticket_assets_asset
        FOREIGN KEY (asset_id) REFERENCES assets (id)
        ON DELETE RESTRICT,

    INDEX idx_ticket_assets_asset (asset_id, ticket_id)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

-- Create unassigned assets

  INSERT INTO assets
  (tag, type, model, assigned_to_id, status, purchased_at, coverage_until)
  VALUES
  ('LAPTOP-ADMIN-001', 'LAPTOP', 'MacBook Pro 14 M3', NULL, 'IN_STOCK', '2025-01-15', '2028-01-15'),
  ('MONITOR-ADMIN-001', 'MONITOR', 'Dell UltraSharp U2723QE', NULL, 'IN_STOCK', '2025-02-10', '2028-02-10'),
  ('PHONE-ADMIN-001', 'PHONE', 'Apple iPhone 15 Pro', NULL, 'IN_STOCK', '2025-03-12', '2027-03-12'),
  ('DOCK-ADMIN-001', 'DOCK', 'Dell Thunderbolt WD22TB4', NULL, 'IN_STOCK', '2025-04-18', '2028-04-18');

-- Create additional unassigned assets
INSERT INTO assets
  (tag, type, model, assigned_to_id, status, purchased_at, coverage_until)
  VALUES
  ('LAPTOP-VP-001', 'LAPTOP', 'MacBook Pro 14 M3', NULL, 'IN_STOCK', '2025-01-15', '2028-01-15'),
  ('MONITOR-VP-001', 'MONITOR', 'Dell UltraSharp U2723QE', NULL, 'IN_STOCK', '2025-02-10', '2028-02-10'),

  ('LAPTOP-AP-001', 'LAPTOP', 'Dell Latitude 7450', NULL, 'IN_STOCK', '2025-03-10', '2028-03-10'),
  ('DOCK-AP-001', 'DOCK', 'Dell Thunderbolt WD22TB4', NULL, 'IN_STOCK', '2025-03-10', '2028-03-10'),

  ('LAPTOP-RP-001', 'LAPTOP', 'Lenovo ThinkPad X1 Carbon', NULL, 'IN_STOCK', '2025-04-12', '2028-04-12'),
  ('PHONE-RP-001', 'PHONE', 'Apple iPhone 15', NULL, 'IN_STOCK', '2025-05-08', '2027-05-08'),

  ('LAPTOP-GP-001', 'LAPTOP', 'HP EliteBook 840 G11', NULL, 'IN_STOCK', '2025-06-17', '2028-06-17'),
  ('KEYBOARD-GP-001', 'KEYBOARD', 'Logitech MX Keys', NULL, 'IN_STOCK', '2025-06-17', '2027-06-17');


  -- STORED PROCEDURES

  DROP PROCEDURE IF EXISTS `create_ticket`;

DELIMITER $$

CREATE PROCEDURE `create_ticket`(
    IN p_title VARCHAR(100),
    IN p_description TEXT,
    IN p_category VARCHAR(20),
    IN p_priority VARCHAR(10),
    IN p_requester_email VARCHAR(255),
    IN p_asset_ids_json LONGTEXT
)
BEGIN
    DECLARE v_requester_id INT DEFAULT NULL;
    DECLARE v_ticket_id BIGINT;

    SELECT u.user_id
      INTO v_requester_id
      FROM users u
     WHERE u.email = p_requester_email
     LIMIT 1;

    IF v_requester_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No user found for the supplied email';
    END IF;

    INSERT INTO tickets (
        title,
        description,
        category,
        priority,
        requester_id
    ) VALUES (
        p_title,
        p_description,
        p_category,
        p_priority,
        v_requester_id
    );

    SET v_ticket_id = LAST_INSERT_ID();

    IF p_asset_ids_json IS NOT NULL
       AND JSON_LENGTH(p_asset_ids_json) > 0 THEN
        INSERT INTO ticket_assets (ticket_id, asset_id)
        SELECT
            v_ticket_id,
            asset_ids.asset_id
        FROM JSON_TABLE(
            p_asset_ids_json,
            '$[*]' COLUMNS (
                asset_id BIGINT PATH '$'
            )
        ) AS asset_ids;
    END IF;

    SELECT
        u.user_id,
        u.name,
        u.email,
        u.mobile_number,
        u.pwd,
        u.create_dt,
        u.status,
        u.role_id,
        v_ticket_id AS ticket_id
    FROM users u
    WHERE u.user_id = v_requester_id;
END$$

DELIMITER ;

CREATE TABLE IF NOT EXISTS asset_assignment_history
  (
      id                BIGINT      NOT NULL AUTO_INCREMENT,
      asset_id          BIGINT      NOT NULL,
      assigned_to_id    INT         NOT NULL,
      assigned_by_id    INT         NULL,
      assigned_at       DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
      unassigned_at     DATETIME(6) NULL,
      unassigned_by_id  INT         NULL,

      active_asset_id BIGINT GENERATED ALWAYS AS
          (CASE WHEN unassigned_at IS NULL THEN asset_id ELSE NULL END) STORED,

      PRIMARY KEY (id),

      CONSTRAINT uq_asset_assignment_one_open
          UNIQUE (active_asset_id),

      CONSTRAINT fk_asset_assignment_asset
          FOREIGN KEY (asset_id)
          REFERENCES assets (id)
          ON DELETE RESTRICT,

      CONSTRAINT fk_asset_assignment_user
          FOREIGN KEY (assigned_to_id)
          REFERENCES users (user_id)
          ON DELETE RESTRICT,
          FOREIGN KEY (assigned_by_id)
          REFERENCES users (user_id)
          ON DELETE SET NULL,

      CONSTRAINT fk_asset_assignment_unassigned_by
          FOREIGN KEY (unassigned_by_id)
          REFERENCES users (user_id)
          ON DELETE SET NULL,

      CONSTRAINT chk_asset_assignment_dates
          CHECK (
              unassigned_at IS NULL
              OR unassigned_at > assigned_at
          ),

      INDEX idx_asset_assignment_timeline
          (asset_id, assigned_at, id),

      INDEX idx_asset_assignment_user_timeline
          (assigned_to_id, assigned_at, id)
  )
  ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


  CREATE TABLE IF NOT EXISTS comments
  (
      id         BIGINT      NOT NULL AUTO_INCREMENT,
      ticket_id  BIGINT      NOT NULL,
      author_id  INT         NOT NULL,
      body       TEXT        NOT NULL,
      created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

      PRIMARY KEY (id),

      CONSTRAINT fk_comments_ticket
          FOREIGN KEY (ticket_id)
          REFERENCES tickets (id)
          ON DELETE CASCADE,

      CONSTRAINT fk_comments_author
          FOREIGN KEY (author_id)
          REFERENCES users (user_id)
          ON DELETE RESTRICT,

      CONSTRAINT chk_comments_body
          CHECK (CHAR_LENGTH(TRIM(body)) > 0),

      INDEX idx_comments_ticket_created (ticket_id, created_at, id),
      INDEX idx_comments_author_created (author_id, created_at, id)
  )
  ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


  CREATE TABLE IF NOT EXISTS notifications
  (
      id                BIGINT      NOT NULL AUTO_INCREMENT,
      recipient_user_id INT         NOT NULL,
      type              VARCHAR(40) NOT NULL,
      ticket_id         BIGINT      NOT NULL,
      comment_id        BIGINT      NOT NULL,
      message           TEXT        NOT NULL,
      read_at           DATETIME(6) NULL,
      created_at        DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

      PRIMARY KEY (id),

      CONSTRAINT fk_notifications_recipient
          FOREIGN KEY (recipient_user_id)
          REFERENCES users (user_id)
          ON DELETE CASCADE,

      CONSTRAINT fk_notifications_ticket
          FOREIGN KEY (ticket_id)
          REFERENCES tickets (id)
          ON DELETE CASCADE,

      CONSTRAINT fk_notifications_comment
          FOREIGN KEY (comment_id)
          REFERENCES comments (id)
          ON DELETE CASCADE,

      CONSTRAINT uq_notifications_comment_recipient
          UNIQUE (recipient_user_id, comment_id, type),

      CONSTRAINT chk_notifications_type
          CHECK (BINARY type IN ('TICKET_COMMENT_ADDED')),

      INDEX idx_notifications_recipient_unread_created
          (recipient_user_id, read_at, created_at, id),
      INDEX idx_notifications_recipient_ticket_unread
          (recipient_user_id, ticket_id, read_at)
  )
  ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

