USE SupplyChain_DB;
GO

SELECT COUNT(*) AS stg_dataco_rows FROM dbo.stg_dataco;   -- expected 180519
SELECT COUNT(*) AS stg_logs_rows   FROM dbo.stg_logs;     -- expected 466728
GO
