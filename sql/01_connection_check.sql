SELECT
    @@SERVERNAME AS ServerName,
    DB_NAME() AS DatabaseName,
    SYSTEM_USER AS ConnectedLogin,
    GETDATE() AS ConnectionTime;
