import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const webRoot = path.join(__dirname, '..')
const src = path.join(webRoot, 'public', 'images')
const dst = path.join(webRoot, 'images')

if (fs.existsSync(src)) {
  fs.mkdirSync(path.dirname(dst), { recursive: true })
  try {
    // 先清理目标目录，避免 Windows 上偶发的目录权限/占用导致 cpSync 失败。
    fs.rmSync(dst, { recursive: true, force: true })
    fs.cpSync(src, dst, { recursive: true })
    console.log('[sync-images] copied public/images -> images (for Live Server 等非 Vite 静态服务)')
  } catch (err) {
    const code = err && err.code ? String(err.code) : 'UNKNOWN'
    console.warn(`[sync-images] skip copy (non-blocking): ${code}`)
  }
} else {
  console.warn('[sync-images] skip: public/images not found')
}
