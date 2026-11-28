/*
Project: Enterprise SQL Business Analytics
Purpose: Create database and logical schemas.
Run this script first.
*/
IF DB_ID(N'MavenMarketAnalytics') IS NULL
BEGIN
    CREATE DATABASE MavenMarketAnalytics;
END;
GO

USE MavenMarketAnalytics;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'stg')
    EXEC(N'CREATE SCHEMA stg');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'analytics')
    EXEC(N'CREATE SCHEMA analytics');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'reporting')
    EXEC(N'CREATE SCHEMA reporting');
GO
