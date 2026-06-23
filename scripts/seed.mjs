// ============================================================
// 建立第一位管理員（admin）
//   - 使用 Service Role key（只在後端腳本，禁止出現在前端）
//   - 同步建立 auth 使用者 + accounts 資料列
//   - 升級後：另建 account_roles（多角色）與 account_institutions（機構歸屬），
//     並設定 active_institution_id＝愛愛院。這是「多角色升級後 admin 不鎖死」的關鍵。
//   - 帳號：admin / 啟動密碼 0000（首次登入強制改）
//   - 可重複執行（已存在則確保關聯資料齊全）
// 執行：npm run seed
// ============================================================
import 'dotenv/config'
import { createClient } from '@supabase/supabase-js'

const url = process.env.SUPABASE_URL || 'http://127.0.0.1:54321'
const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY
const DOMAIN = process.env.VITE_FAKE_EMAIL_DOMAIN || 'aiai.local'

if (!serviceKey) {
  console.error('✗ 找不到 SUPABASE_SERVICE_ROLE_KEY，請先設定 .env（見 .env.example）')
  process.exit(1)
}

const ADMIN_EMPLOYEE_NO = 'admin'
const ADMIN_NAME = '系統管理員'
const ADMIN_PASSWORD = '0000' // 4 碼啟動密碼，首登強制更改
const ADMIN_ROLE_ID = '00000000-0000-0000-0000-000000000001'
const AIAI_INSTITUTION_ID = 'a0000000-0000-0000-0000-000000000001' // 預設機構：愛愛院（見 0013 migration）
const adminEmail = `${ADMIN_EMPLOYEE_NO}@${DOMAIN}`

const supabase = createClient(url, serviceKey, {
  auth: { autoRefreshToken: false, persistSession: false },
})

async function findAuthUserByEmail(email) {
  // 簡單分頁尋找（本地資料量小）
  for (let page = 1; page <= 5; page++) {
    const { data, error } = await supabase.auth.admin.listUsers({ page, perPage: 200 })
    if (error) throw error
    const u = data.users.find((x) => x.email === email)
    if (u) return u
    if (data.users.length < 200) break
  }
  return null
}

async function main() {
  // 1) 確保 auth 使用者 + accounts 列
  let userId
  const { data: existing } = await supabase
    .from('accounts')
    .select('id')
    .eq('employee_no', ADMIN_EMPLOYEE_NO)
    .maybeSingle()

  if (existing) {
    userId = existing.id
    console.log('✓ 管理員帳號已存在，確認關聯資料齊全…')
  } else {
    const { data: created, error: createErr } = await supabase.auth.admin.createUser({
      email: adminEmail,
      password: ADMIN_PASSWORD,
      email_confirm: true,
    })
    if (createErr) {
      // 可能 auth 使用者已存在，但 accounts 列缺失 → 找出來補建
      const found = await findAuthUserByEmail(adminEmail)
      if (!found) throw createErr
      userId = found.id
    } else {
      userId = created.user.id
    }

    const { error: insErr } = await supabase.from('accounts').insert({
      id: userId,
      employee_no: ADMIN_EMPLOYEE_NO,
      name: ADMIN_NAME,
      role_id: ADMIN_ROLE_ID,
      status: 'active',
      must_change_password: true,
      active_institution_id: AIAI_INSTITUTION_ID,
    })
    if (insErr) throw insErr
    console.log('✓ 已建立管理員帳號')
  }

  // 2) 補上目前所在機構（既有帳號若缺）
  await supabase
    .from('accounts')
    .update({ active_institution_id: AIAI_INSTITUTION_ID })
    .eq('id', userId)
    .is('active_institution_id', null)

  // 3) 確保 admin 角色（多角色表）— 不可缺，否則 is_admin() 會失效
  const { error: arErr } = await supabase
    .from('account_roles')
    .upsert({ account_id: userId, role_id: ADMIN_ROLE_ID }, { onConflict: 'account_id,role_id' })
  if (arErr) throw arErr

  // 4) 確保機構歸屬
  const { error: aiErr } = await supabase
    .from('account_institutions')
    .upsert(
      { account_id: userId, institution_id: AIAI_INSTITUTION_ID },
      { onConflict: 'account_id,institution_id' }
    )
  if (aiErr) throw aiErr

  console.log(`   員工編號：${ADMIN_EMPLOYEE_NO}`)
  console.log(`   啟動密碼：${ADMIN_PASSWORD}（首次登入會強制更改）`)
  console.log('   角色：admin（多角色表已建立）　機構：愛愛院')
}

main().catch((e) => {
  console.error('✗ 建立失敗：', e.message || e)
  process.exit(1)
})
