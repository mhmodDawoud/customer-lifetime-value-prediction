USE EcommerceDB;
GO

-- Check Session 57
SELECT
    s.session_id,
    s.status AS session_status,
    r.status AS request_status,
    r.command,
    r.wait_type,
    r.blocking_session_id
FROM sys.dm_exec_sessions s
LEFT JOIN sys.dm_exec_requests r
    ON s.session_id = r.session_id
WHERE s.session_id = 57;

-- Check transactions table size
EXEC sp_spaceused 'dbo.transactions';

-- Check transactions indexes
SELECT
    name,
    type_desc,
    is_primary_key
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.transactions');