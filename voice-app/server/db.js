const { Pool, Client } = require('pg');

// تنظیمات دیتابیس شما
const dbConfig = {
  user: process.env.PGUSER || 'postgres',
  host: process.env.PGHOST || '127.0.0.1',
  database: process.env.PGDATABASE || 'green_chat',
  password: process.env.PGPASSWORD,
  port: Number(process.env.PGPORT || 5432),
};

// ایجاد Pool برای استفاده در برنامه (متصل به green_chat)
const pool = new Pool(dbConfig);

// تابع راه‌اندازی خودکار
const initializeDatabase = async () => {
  // 1. اتصال موقت به دیتابیس پیش‌فرض 'postgres' برای چک کردن و ساختن DB جدید
  const client = new Client({
    ...dbConfig,
    database: 'postgres'
  });

  try {
    await client.connect();

    // بررسی اینکه آیا دیتابیس وجود دارد یا نه
    const checkDbResult = await client.query(
      `SELECT 1 FROM pg_database WHERE datname = '${dbConfig.database}'`
    );

    if (checkDbResult.rowCount === 0) {
      console.log(`Database "${dbConfig.database}" not found. Creating...`);
      // ساخت دیتابیس (CREATE DATABASE نمیتواند در تراکنش باشد، که اینجا اوکی است)
      await client.query(`CREATE DATABASE "${dbConfig.database}"`);
      console.log(`Database "${dbConfig.database}" created successfully.`);
    } else {
      console.log(`Database "${dbConfig.database}" already exists.`);
    }
  } catch (err) {
    console.error('Error checking/creating database:', err.message);
  } finally {
    // بستن اتصال موقت
    await client.end();
  }

  // 2. ساخت جدول‌های مورد نیاز (Users) داخل دیتابیس جدید
  // الان که مطمئنیم دیتابیس هست، از pool اصلی استفاده می‌کنیم
  try {
    const createTableQuery = `
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        otp_code VARCHAR(6),
        otp_expires_at TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `;
    await pool.query(createTableQuery);
    console.log('Tables initialized successfully.');
  } catch (err) {
    // اگر ارور "database does not exist" داد یعنی هنوز ساخته نشده یا مشکلی پیش آمده
    console.error('Error creating tables:', err.message);
  }
};

// اجرای تابع راه‌اندازی هنگام شروع برنامه
initializeDatabase();

module.exports = pool;