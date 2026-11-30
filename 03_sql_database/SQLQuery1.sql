/* ==========================================================================
   1. DATABASE
   ========================================================================== */
USE master;
GO
IF DB_ID(N'SupplyChain_DB') IS NULL
BEGIN
    CREATE DATABASE SupplyChain_DB;
END
GO
USE SupplyChain_DB;
GO
