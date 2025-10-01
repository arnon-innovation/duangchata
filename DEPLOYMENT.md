# 🚀 Deployment Checklist

## Pre-Deployment

### 1. Environment Variables Setup

ตรวจสอบว่าตั้งค่าครบทุกตัว:

```bash
# LINE Login (OpenID Connect)
LINE_CHANNEL_ID=xxxxxxxxxxxxx
LINE_CHANNEL_SECRET=xxxxxxxxxxxxx
LINE_REDIRECT_URI=https://your-domain.com/auth/line/callback

# LINE Messaging API (Bot)
LINE_MESSAGING_CHANNEL_SECRET=xxxxxxxxxxxxx
LINE_MESSAGING_CHANNEL_TOKEN=xxxxxxxxxxxxx

# Application Settings
APP_URL=https://your-domain.com
SECRET_KEY_BASE=xxxxxxxxxxxxx
RAILS_ENV=production
RAILS_LOG_TO_STDOUT=true

# Database (if using PostgreSQL)
DATABASE_URL=postgresql://user:password@host:5432/database
```

### 2. Database Preparation

```bash
# รัน migrations
rails db:migrate RAILS_ENV=production

# (Optional) รัน seeds
rails db:seed RAILS_ENV=production
```

### 3. Assets Compilation

```bash
# Precompile assets
rails assets:precompile RAILS_ENV=production
```

### 4. Security Check

```bash
# Run Brakeman security scanner (if installed)
bin/brakeman

# Check for vulnerabilities
bundle audit
```

## LINE Developers Configuration

### 1. LINE Login Channel

1. ไปที่ https://developers.line.biz/console/
2. เลือก Provider และ Channel (LINE Login)
3. ตั้งค่า Callback URL:
   ```
   https://your-domain.com/auth/line/callback
   ```

### 2. LINE Messaging API Channel

1. เลือก Channel (Messaging API)
2. ตั้งค่า Webhook URL:
   ```
   https://your-domain.com/line/webhook
   ```
3. เปิด **Use webhook** = ON
4. ปิด **Auto-reply messages** = OFF
5. Issue Channel Access Token (Long-lived)

## Deployment Steps

### Option 1: Deploy with Kamal

```bash
# First time setup
kamal setup

# Deploy
kamal deploy

# Check status
kamal app logs
```

### Option 2: Deploy to Heroku

```bash
# Create Heroku app
heroku create your-app-name

# Add PostgreSQL
heroku addons:create heroku-postgresql:mini

# Set environment variables
heroku config:set LINE_CHANNEL_ID=xxxxx
heroku config:set LINE_CHANNEL_SECRET=xxxxx
# ... (set all variables)

# Deploy
git push heroku main

# Run migrations
heroku run rails db:migrate

# Open app
heroku open
```

### Option 3: Deploy to Railway

1. Connect GitHub repository
2. Set environment variables in Railway dashboard
3. Deploy automatically on push

## Post-Deployment Testing

### 1. Health Check

```bash
curl https://your-domain.com/up
# Should return 200 OK
```

### 2. Test LINE Login

1. ไปที่ https://your-domain.com
2. คลิก "Login with LINE"
3. ตรวจสอบการ redirect และ callback

### 3. Test Webhook

ใน LINE Developers Console:

1. ไปที่ Messaging API > Webhook settings
2. กด **Verify**
3. ควรได้ status 200 OK

### 4. Test LINE Bot

1. สแกน QR Code ของ LINE Official Account
2. เพิ่มเป็นเพื่อน
3. ทดสอบส่งข้อความ "ดูดวงวันนี้"
4. ตรวจสอบว่า Bot ตอบกลับ

### 5. Test Features

- [ ] LINE Login ทำงาน
- [ ] กรอกข้อมูลโปรไฟล์ได้
- [ ] ดูดวงรายวันได้
- [ ] ดูดวงรายสัปดาห์ได้
- [ ] ดูดวงรายเดือนได้
- [ ] ประวัติการดูดวงแสดงผล
- [ ] LINE Bot ตอบกลับข้อความ
- [ ] Quick Reply Buttons ทำงาน

## Rich Menu Setup (Optional)

### 1. Generate Rich Menu Image

```bash
# สร้างรูปจาก HTML template
bin/generate_richmenu

# หรือสร้างเองแล้วบันทึกเป็น public/line_richmenu.png
```

### 2. Upload Rich Menu

```bash
# Production
RAILS_ENV=production rails line:setup_rich_menu
```

### 3. Verify Rich Menu

```bash
# List all rich menus
RAILS_ENV=production rails line:list_rich_menus
```

## Monitoring

### 1. Application Logs

```bash
# Kamal
kamal app logs -f

# Heroku
heroku logs --tail

# Direct server
tail -f log/production.log
```

### 2. Error Tracking

ติดตั้ง Error Tracking Service (แนะนำ):

- Sentry
- Rollbar
- Honeybadger

### 3. Uptime Monitoring

ติดตั้ง Uptime Monitor:

- UptimeRobot
- Pingdom
- StatusCake

## Backup Strategy

### 1. Database Backup

```bash
# PostgreSQL backup
pg_dump database_name > backup.sql

# Heroku
heroku pg:backups:capture
heroku pg:backups:download
```

### 2. Environment Variables Backup

บันทึก environment variables ไว้ในที่ปลอดภัย (1Password, etc.)

## Performance Optimization

### 1. Enable Caching

```ruby
# config/environments/production.rb
config.cache_classes = true
config.action_controller.perform_caching = true
```

### 2. Database Indexes

ตรวจสอบว่ามี index ครบ:

```sql
-- members table
CREATE INDEX index_members_on_provider_and_uid ON members(provider, uid);

-- fortune_readings table
CREATE INDEX index_fortune_readings_on_member_id ON fortune_readings(member_id);
CREATE UNIQUE INDEX index_fortune_readings_unique ON fortune_readings(member_id, reading_date, reading_type);
```

### 3. CDN Setup (Optional)

ใช้ CDN สำหรับ static assets:

- Cloudflare
- AWS CloudFront
- Fastly

## Security Hardening

### 1. SSL/HTTPS

ตรวจสอบว่าใช้ HTTPS:

```ruby
# config/environments/production.rb
config.force_ssl = true
```

### 2. Security Headers

```ruby
# config/application.rb
config.action_dispatch.default_headers = {
  'X-Frame-Options' => 'SAMEORIGIN',
  'X-XSS-Protection' => '1; mode=block',
  'X-Content-Type-Options' => 'nosniff'
}
```

### 3. Rate Limiting

พิจารณาติดตั้ง rate limiting gem:

```ruby
gem 'rack-attack'
```

## Scaling Considerations

### When to Scale

- Response time > 200ms consistently
- CPU usage > 70%
- Memory usage > 80%
- Database connection pool saturated

### Horizontal Scaling

```bash
# Kamal - scale to 3 servers
kamal deploy --hosts=server1,server2,server3

# Heroku - scale dynos
heroku ps:scale web=2
```

### Database Scaling

- Add read replicas
- Enable connection pooling
- Consider moving to managed database (RDS, etc.)

## Troubleshooting

### Issue: Webhook not working

1. ตรวจสอบ HTTPS
2. ตรวจสอบ environment variables
3. ดู logs: `tail -f log/production.log`
4. Verify signature validation

### Issue: LINE Login redirect fails

1. ตรวจสอบ Callback URL ใน LINE Console
2. ตรวจสอบ `LINE_REDIRECT_URI` environment variable
3. ตรวจสอบ HTTPS certificate

### Issue: Bot ไม่ตอบกลับ

1. ตรวจสอบ `LINE_MESSAGING_CHANNEL_TOKEN`
2. ตรวจสอบว่า Webhook enabled
3. ตรวจสอบว่า Auto-reply disabled
4. ดู logs สำหรับ errors

### Issue: Database connection errors

1. ตรวจสอบ `DATABASE_URL`
2. ตรวจสอบ connection pool size
3. รัน migrations: `rails db:migrate RAILS_ENV=production`

## Rollback Plan

### Kamal Rollback

```bash
kamal rollback
```

### Heroku Rollback

```bash
heroku releases
heroku rollback v123
```

### Manual Rollback

1. Deploy previous version
2. Rollback database migrations (if needed)
3. Clear cache
4. Restart application

## Success Metrics

- [ ] Uptime > 99.9%
- [ ] Response time < 200ms (p95)
- [ ] Error rate < 0.1%
- [ ] LINE Bot response time < 3s
- [ ] User satisfaction > 4.5/5

## Post-Launch Monitoring (First 24 Hours)

- [ ] Monitor error logs every hour
- [ ] Check performance metrics
- [ ] Verify all features working
- [ ] Collect user feedback
- [ ] Monitor database performance
- [ ] Check webhook delivery rate

## Maintenance Schedule

### Daily

- Check error logs
- Monitor uptime

### Weekly

- Review performance metrics
- Check database size
- Review user feedback

### Monthly

- Update dependencies
- Security audit
- Performance optimization
- Backup verification

---

## Quick Commands Reference

```bash
# Health check
curl https://your-domain.com/up

# Check Rails console
RAILS_ENV=production rails console

# Run migrations
RAILS_ENV=production rails db:migrate

# Check logs
tail -f log/production.log

# Test LINE Bot
RAILS_ENV=production rails line:test_connection

# Setup Rich Menu
RAILS_ENV=production rails line:setup_rich_menu

# List Rich Menus
RAILS_ENV=production rails line:list_rich_menus
```

---

**Good luck with your deployment! 🚀**
