# 🔮 Ounrak Fate - ระบบดูดวงผ่าน LINE

ระบบดูดวงออนไลน์ที่ผสานเทคโนโลยี LINE Login และ LINE Bot เข้าด้วยกัน ให้ผู้ใช้สามารถ Login ผ่าน LINE, กรอกข้อมูลโหราศาสตร์ และดูดวงรายวัน/สัปดาห์/เดือนผ่าน Web และ LINE Chat

## ✨ Features

### 🔐 Authentication

- ✅ LINE Login (OpenID Connect)
- ✅ Email/Password Login (optional)
- ✅ Session Management

### 👤 Profile Management

- ✅ บันทึกข้อมูลโหราศาสตร์
  - วันเกิด (Birth Date)
  - เวลาเกิด (Birth Time)
  - สถานที่เกิด (Birth Place) พร้อม GPS
  - เบอร์โทรศัพท์
- ✅ Profile Completion Check
- ✅ Data Validation (Thai phone format, date validation)

### 🔮 Fortune Telling

- ✅ Daily Fortune (ดูดวงรายวัน) - 1 เครดิต
- ✅ Weekly Fortune (ดูดวงรายสัปดาห์) - 2 เครดิต
- ✅ Monthly Fortune (ดูดวงรายเดือน) - 3 เครดิต
- ✅ Fortune History
- ✅ Life Path Number Calculation (Numerology)
- ✅ Credits System

### 💳 Payment System

- ✅ PromptPay QR Code Payment
- ✅ Package System (5 แพ็คเกจ)
- ✅ Transaction Management
- ✅ Auto-verification (Mock)
- ✅ Credits Top-up
- ✅ Payment History
- ✅ Real-time Status Check
- ✅ 15-minute Expiration

### 💬 LINE Bot Integration

- ✅ Webhook Handler
- ✅ Signature Validation
- ✅ Text Commands (Thai/English)
- ✅ Flex Messages (Beautiful card-based UI)
- ✅ Quick Reply Buttons
- ✅ Rich Menu Support
- ✅ Event Handling (Message, Follow, Unfollow)

### 🎨 UI/UX

- ✅ Responsive Design
- ✅ Thai Language Interface
- ✅ Gradient Colors
- ✅ Beautiful Fortune Display Cards
- ✅ Vue.js Components (via Importmap)

## 🛠 Tech Stack

### Backend

- **Ruby**: 3.3+
- **Rails**: 8.0.2.1
- **Database**: SQLite3 (Development), PostgreSQL recommended (Production)
- **Authentication**: OmniAuth (LINE OpenID Connect)
- **LINE SDK**: line-bot-api 2.x (Messaging API v2 client)

### Frontend

- **Asset Pipeline**: Propshaft
- **JavaScript**: Importmap-rails
- **Framework**: Hotwire (Turbo + Stimulus)
- **UI Library**: Vue.js 3 (via CDN)
- **CSS**: Tailwind-like utilities (manual)

### Deployment

- **Server**: Puma
- **Container**: Docker support
- **Deployment**: Kamal ready

## 📋 Prerequisites

- Ruby 3.3 or higher
- Rails 8.0+
- LINE Developers Account
- 2 LINE Channels:
  1. LINE Login Channel (OpenID Connect)
  2. LINE Messaging API Channel

## 🚀 Quick Start

### 1. Clone Repository

```bash
git clone <repository-url>
cd ounrak-fate
```

### 2. Install Dependencies

```bash
bundle install
```

### 3. Setup Database

```bash
rails db:create
rails db:migrate
rails db:seed
```

### 4. Configure Environment Variables

Create `.env` file or set environment variables:

```bash
# LINE Login (OpenID Connect)
LINE_CHANNEL_ID=your_login_channel_id
LINE_CHANNEL_SECRET=your_login_channel_secret
LINE_REDIRECT_URI=http://localhost:3000/auth/line/callback

# LINE Messaging API (Bot)
LINE_MESSAGING_CHANNEL_SECRET=your_messaging_channel_secret
LINE_MESSAGING_CHANNEL_TOKEN=your_messaging_channel_token

# Application
APP_URL=http://localhost:3000
SECRET_KEY_BASE=your_secret_key_base
```

### 5. Start Server

```bash
bin/rails server
```

Visit `http://localhost:3000`

## 📚 Documentation

- **[LINE_BOT_SETUP.md](LINE_BOT_SETUP.md)** - LINE Bot Configuration Guide
- **[RICH_MENU_GUIDE.md](RICH_MENU_GUIDE.md)** - Rich Menu Image Creation Guide
- **[gems/ounrak_fate-core](gems/ounrak_fate-core/README.md)** - gem สูตรดูดวงและ PromptPay สำหรับระบบอื่น
- **[ADR 0001](docs/adr/0001-core-gem.md)** - เหตุผลที่แยก gem

## 🎯 LINE Bot Commands

### Thai Commands

- `ดูดวงวันนี้` - Daily fortune
- `ดูดวงสัปดาห์` - Weekly fortune
- `ดูดวงเดือน` - Monthly fortune
- `ประวัติ` - Fortune history
- `โปรไฟล์` - User profile
- `เมนู` / `help` - Show help menu

### English Commands (Alternative)

- `daily` - Daily fortune
- `weekly` - Weekly fortune
- `monthly` - Monthly fortune
- `history` - Fortune history
- `profile` - User profile

## 🔧 Development Tools

### Run Tests

```bash
bin/rails test

# เทสต์ของ gem แกนกลาง (gems/ounrak_fate-core)
(cd gems/ounrak_fate-core && bundle install && bundle exec rake test)
```

### Console

```bash
bin/rails console
```

### Database Console

```bash
bin/rails dbconsole
```

### LINE Bot Tasks

```bash
# Test LINE Bot connection
rails line:test_connection

# Setup Rich Menu
rails line:setup_rich_menu

# List Rich Menus
rails line:list_rich_menus

# Delete Rich Menu
rails line:delete_rich_menu[RICH_MENU_ID]

# Delete all Rich Menus
rails line:delete_all_rich_menus
```

## 📁 Project Structure

```
app/
├── controllers/
│   ├── application_controller.rb
│   ├── sessions_controller.rb       # Authentication
│   ├── members_controller.rb        # User registration
│   ├── profiles_controller.rb       # Profile management
│   ├── fortune_readings_controller.rb # Fortune telling
│   └── line_webhook_controller.rb   # LINE Bot webhook
├── models/
│   ├── member.rb                    # User model
│   └── fortune_reading.rb           # Fortune record
├── services/
│   └── fortune_calculator.rb        # Saves readings from the core gem
└── views/
    ├── sessions/                    # Login pages
    ├── members/                     # Registration pages
    ├── profiles/                    # Profile pages
    └── fortune_readings/            # Fortune display pages

config/
├── routes.rb                        # URL routing
├── database.yml                     # Database config
└── initializers/
    └── omniauth.rb                  # LINE Login config

db/
├── migrate/
│   ├── 20250919125044_create_members.rb
│   ├── 20250919125748_add_line_fields_to_members.rb
│   ├── 20251001084519_add_astrology_fields_to_members.rb
│   └── 20251001084953_create_fortune_readings.rb
└── schema.rb                        # Database schema

lib/
└── tasks/
    ├── line.rake                    # LINE Bot Rake tasks
    └── setup_line_rich_menu.rb      # Rich Menu setup script
```

## 🎨 Fortune Calculation Algorithm

ระบบใช้ **Life Path Number** จากวันเกิด (Numerology) โค้ดอยู่ใน [gems/ounrak_fate-core](gems/ounrak_fate-core/README.md):

```ruby
# Example: 1990-01-15
# 1 + 9 + 9 + 0 + 0 + 1 + 1 + 5 = 26
# 2 + 6 = 8
# Life Path Number = 8
```

แต่ละเลขมีความหมาย:

- **1**: ผู้นำ, มั่นใจ, อิสระ
- **2**: ความสามัคคี, ความร่วมมือ
- **3**: ความคิดสร้างสรรค์, การสื่อสาร
- **4**: มั่นคง, ระเบียบ, วินัย
- **5**: เสรีภาพ, การผจญภัย
- **6**: ความรับผิดชอบ, ครอบครัว
- **7**: ปัญญา, การค้นหา
- **8**: ความสำเร็จ, อำนาจ
- **9**: มนุษยธรรม, การให้

## 🔐 Security

- ✅ CSRF Protection
- ✅ Password Hashing (bcrypt)
- ✅ LINE Webhook Signature Validation
- ✅ Secure Session Management
- ✅ Environment Variables for Secrets

## 🚢 Deployment

### Using Kamal

```bash
kamal setup
kamal deploy
```

### Environment Variables (Production)

Make sure to set all required environment variables in your production server.

## 🧪 Testing Locally with ngrok

```bash
# Install ngrok
brew install ngrok

# Run Rails server
bin/rails server -p 3000

# Open tunnel
ngrok http 3000

# Update LINE Webhook URL to https://your-ngrok-url.ngrok.io/line/webhook
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📝 License

สงวนลิขสิทธิ์ (All rights reserved) โค้ดเปิดให้อ่านได้ แต่ห้ามนำไปใช้ ดัดแปลง หรือเผยแพร่ต่อโดยไม่ได้รับอนุญาตเป็นลายลักษณ์อักษรจากเจ้าของ repository

## 👥 Authors

- Your Name - Initial work

## 🙏 Acknowledgments

- LINE Developers for API and SDK
- Rails Community
- Numerology and Astrology communities

## 📞 Support

For issues and questions:

- Open an issue on GitHub
- Check documentation in `LINE_BOT_SETUP.md` and `RICH_MENU_GUIDE.md`
