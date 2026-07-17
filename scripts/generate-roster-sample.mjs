/**
 * 生成「学生预录名单」批量导入示例 Excel（与 src/rosterExcel.js 表头兼容）。
 * 运行：npm run sample:roster
 */
import * as XLSX from 'xlsx'
import { mkdirSync, writeFileSync } from 'fs'
import { dirname, join } from 'path'
import { fileURLToPath } from 'url'

const __dirname = dirname(fileURLToPath(import.meta.url))
const outDir = join(__dirname, '../public/samples')
mkdirSync(outDir, { recursive: true })

const zhHeader = ['学号', '姓名', '学院', '班级', '校区', '学籍状态', '专业', '年级']
const zhRows = [
  ['2021001', '张三', '计算机学院', '计科1班', '本部校区', '在读', '计算机科学与技术', '2021级'],
  ['2021002', '李四', '计算机学院', '计科1班', '本部校区', '在读', '计算机科学与技术', '2021级'],
  ['2021003', '王五', '软件学院', '软工2班', '南校区', '在读', '软件工程', '2021级'],
  ['2022001', '赵六', '经济管理学院', '工商1班', '本部校区', '在读', '工商管理', '2022级'],
  ['2022002', '钱七', '外国语学院', '英语3班', '北校区', '在读', '英语', '2022级'],
  ['2022003', '孙八', '机械工程学院', '机制2班', '本部校区', '在读', '机械设计制造及其自动化', '2022级'],
  ['2023001', '周九', '电子信息学院', '电信1班', '南校区', '在读', '电子信息工程', '2023级'],
  ['2023002', '吴十', '数学学院', '信计1班', '本部校区', '在读', '信息与计算科学', '2023级'],
  ['2023003', '郑一', '艺术学院', '视觉1班', '本部校区', '在读', '视觉传达设计', '2023级'],
  ['2023010', '陈二', '计算机学院', '计科2班', '本部校区', '在读', '计算机科学与技术', '2023级'],
  ['2023011', '林三', '法学院', '法学1班', '本部校区', '在读', '法学', '2023级'],
  ['2023012', '黄四', '医学院', '临床1班', '南校区', '在读', '临床医学', '2023级'],
  ['2024001', '刘五', '土木工程学院', '土木1班', '本部校区', '在读', '土木工程', '2024级'],
  ['2024002', '杨六', '化学学院', '应化1班', '本部校区', '在读', '应用化学', '2024级'],
  ['2024003', '朱七', '新闻学院', '新闻1班', '北校区', '在读', '新闻学', '2024级']
]

const enHeader = ['studentId', 'name', 'college', 'className', 'campus', 'enrollmentStatus', 'major', 'grade']
const enRows = [
  ['EN2025001', 'Alice Chen', 'School of CS', 'CS-501', 'North', 'enrolled', 'Computer Science', '2025'],
  ['EN2025002', 'Bob Wang', 'School of CS', 'CS-501', 'North', 'enrolled', 'Computer Science', '2025'],
  ['EN2025003', 'Carol Liu', 'Business School', 'BA-102', 'Main', 'enrolled', 'Business Admin', '2025']
]

function writeBook(filename, aoa, sheetName) {
  const ws = XLSX.utils.aoa_to_sheet(aoa)
  const wb = XLSX.utils.book_new()
  XLSX.utils.book_append_sheet(wb, ws, sheetName)
  const path = join(outDir, filename)
  XLSX.writeFile(wb, path)
  return path
}

const p1 = writeBook('roster-import-sample-zh.xlsx', [zhHeader, ...zhRows], '预录名单')
const p2 = writeBook('roster-import-sample-en.xlsx', [enHeader, ...enRows], 'Roster')

const readme = `预录名单导入示例（生成自 npm run sample:roster）

- roster-import-sample-zh.xlsx：中文表头，约 15 条，可直接在管理端「学生预录名单」里选学校后上传测试。
- roster-import-sample-en.xlsx：英文表头，3 条，同样可用。

必填列（有其一表头即可）：学号/studentId、姓名/name、学院/college、班级/class 或 className。
可选：校区、学籍状态、专业、年级。

注意：导入前请在后台「服务学校」里存在与所选学校 code 一致的学校，否则会报学校代码无效。
`
writeFileSync(join(outDir, 'README.txt'), readme, 'utf8')

console.log('Written:', p1)
console.log('Written:', p2)
console.log('Written:', join(outDir, 'README.txt'))
