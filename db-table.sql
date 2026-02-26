-- Tabella per lo script fd_driftemu (emulatore drift)
-- Memorizza le targhe dei veicoli con chip emulatore installato

CREATE TABLE IF NOT EXISTS `emulatoredrift` (
    `plate` VARCHAR(20) NOT NULL,
    PRIMARY KEY (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
