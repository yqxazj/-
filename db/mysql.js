/**
 * MySQL 连接与查询基础模块
 * 主要用途（中文）：
 * - 判断当前存储模式是否启用 mysql。
 * - 初始化连接池、执行查询、封装 SSL 与连接参数逻辑。
 * - 为路由层与仓库层提供统一数据库访问入口。
 */
const mysql = require('mysql2/promise')
const fs = require('fs')

let pool = null

function mysqlEnabled() {
  return String(process.env.STORAGE_DRIVER || 'json').toLowerCase() === 'mysql'
}

function sslOption() {
  const v = String(process.env.MYSQL_SSL || '').toLowerCase()
  if (v === '0' || v === 'false' || v === 'off') return undefined
  if (v === '1' || v === 'true' || v === 'on' || v === 'require') {
    const caPath = process.env.MYSQL_SSL_CA
    const rejectUnauthorized = String(process.env.MYSQL_SSL_REJECT_UNAUTHORIZED || '1') !== '0'
    if (caPath && fs.existsSync(caPath)) {
      return { ca: fs.readFileSync(caPath), rejectUnauthorized }
    }
    return { rejectUnauthorized }
  }
  return undefined
}

function getConfig() {
  const ssl = sslOption()
  return {
    host: process.env.MYSQL_HOST || '127.0.0.1',
    port: Number(process.env.MYSQL_PORT || 3306),
    user: process.env.MYSQL_USER || 'root',
    password: process.env.MYSQL_PASSWORD || '',
    database: process.env.MYSQL_DATABASE || 'campus_system',
    charset: 'utf8mb4',
    connectionLimit: Number(process.env.MYSQL_POOL_SIZE || 10),
    connectTimeout: Math.max(1000, Number(process.env.MYSQL_CONNECT_TIMEOUT_MS || 10000)),
    timezone: 'Z',
    ...(ssl ? { ssl } : {})
  }
}

async function initMysqlPool() {
  if (pool) return pool
  pool = mysql.createPool(getConfig())
  await pool.query('SELECT 1')
  return pool
}

async function query(sql, params = []) {
  const p = await initMysqlPool()
  return p.query(sql, params)
}

async function closeMysqlPool() {
  if (!pool) return
  const p = pool
  pool = null
  await p.end()
}

module.exports = {
  mysqlEnabled,
  getConfig,
  initMysqlPool,
  query,
  closeMysqlPool
}
