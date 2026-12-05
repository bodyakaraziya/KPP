import 'package:flutter/material.dart';

/// Уніфікована система перекладів додатку FishLog.
///
/// Зберігаємо мову як 'uk' / 'en' (внутрішньо), а в інтерфейсі показуємо
/// 'УКР' / 'ENG'. Користувач-entered дані (назви водойм, снастей, риби тощо)
/// не перекладаються.
class AppLocalizations {
  static final Map<String, Map<String, String>> _translations = {
    'uk': {
      // --- General / navigation ---
      'app.title': 'Щоденник риболовлі',
      'nav.home': 'Головна',
      'nav.trips': 'Виїзди',
      'nav.water_bodies': 'Водойми',
      'nav.profile': 'Профіль',
      'back': 'Назад',
      'save': 'Зберегти',
      'cancel': 'Скасувати',
      'edit': 'Редагувати',
      'delete': 'Видалити',
      'add': 'Додати',
      'search': 'Пошук',
      'no_options': 'Немає варіантів',
      'apply': 'Застосувати',
      'reset': 'Скинути',

      // --- Auth ---
      'auth.login.title': 'Увійти в обліковий запис',
      'auth.login.email': 'Електронна пошта',
      'auth.login.password': 'Пароль',
      'auth.login.button': 'Увійти',
      'auth.login.no_account': 'Немає облікового запису? ',
      'auth.login.signup': 'Зареєструватися',
      'auth.login.forgot_password': 'Забули пароль?',
      'auth.login.welcome': 'З поверненням',
      'auth.login.subtitle': 'Увійдіть, щоб продовжити вести щоденник',
      'auth.login.password_hint': 'Щонайменше 8 символів',
      'auth.error.auth_failed': 'Помилка авторизації',

      'auth.register.title': 'Створити обліковий запис',
      'auth.register.subtitle': 'Почніть зберігати свої рибальські історії',
      'auth.register.name': "Ім'я",
      'auth.register.name_hint': "Ваше ім'я",
      'auth.register.email': 'Електронна пошта',
      'auth.register.password': 'Пароль',
      'auth.register.confirm_password': 'Підтвердити пароль',
      'auth.register.confirm_password_hint': 'Повторіть пароль',
      'auth.register.button': 'Зареєструватися',
      'auth.register.has_account': 'Вже є обліковий запис? ',
      'auth.register.login': 'Увійти',
      'auth.error.registration_failed': 'Помилка реєстрації',
      'auth.email_verification_sent': 'Лист для підтвердження пошти надіслано на {email}. Будь ласка, підтвердьте адресу перед входом.',

      'auth.forgot_password.title': 'Відновлення паролю',
      'auth.forgot_password.email_label': 'Електронна пошта',
      'auth.forgot_password.email_hint': 'Введіть свою електронну пошту...',
      'auth.forgot_password.send': 'Надіслати посилання',
      'auth.forgot_password.cancel': 'Скасувати',
      'auth.forgot_password.subtitle': 'Введіть вашу електронну пошту, і ми надішлемо посилання, яке відкриє додаток для скидання пароля',
      'auth.password_reset_sent': 'Посилання для скидання пароля надіслано на вашу пошту. Відкрийте лист і перейдіть за посиланням.',
      'auth.error.password_reset_failed': 'Помилка відновлення пароля',

      // --- Home screen ---
      'home.greeting': 'Привіт, {name}!',
      'home.greeting_guest': 'Привіт, Користувач!',
      'home.day_wish': 'Гарний день для риболови!',
      'home.arsenal': 'Мій арсенал',
      'home.arsenal_sub': 'Снасті під рукою',
      'home.no_tackle': 'Снастей ще немає',
      'home.arsenal_add_first':
          'Додайте першу снасть в розділі «Снасті», і вона тут з\'явиться.',
      'home.arsenal_all': 'Весь арсенал',
      'home.season_stats': 'Статистика сезону',
      'home.season_stats_sub': 'ВИЇЗДИ ЗА СЕЗОН',
      'home.season_stats_subtitle': 'Ваші досягнення та динаміка улову',
      'home.total_catch': 'ЗАГАЛЬНИЙ УЛОВ',
      'home.best_trophy': 'НАЙКРАЩИЙ ТРОФЕЙ',
      'home.detailed_stats': 'Детальна статистика',

      // --- Trips ---
      'trips.title': 'Виїзди',
      'trips.empty': 'Виїздів ще немає',
      'trips.empty_sub': 'Додайте перший виїзд, щоб розпочати',
      'trips.add_trip': 'Додати виїзд',
      'trips.filters.title': 'Фільтри виїздів',
      'trips.filters.sub': 'Показано всі виїзди',
      'trips.filters.expanded_sub': 'Оберіть потрібні параметри',
      'trips.filters.water_body': 'Водойма',
      'trips.filters.water_body_hint': 'Оберіть водойму',
      'trips.filters.water_body_all': 'Усі водойми',
      'trips.filters.period': 'Період',
      'trips.filters.period_hint': 'Оберіть період',
      'trips.filters.period_week': 'За тиждень',
      'trips.filters.period_month': 'За місяць',
      'trips.filters.period_year': 'За рік',
      'trips.filters.period_all': 'За весь час',
      'trips.filters.period_custom': 'З {start} по {end}',
      'trips.filters.fish_type': 'Вид риби',
      'trips.filters.fish_type_hint': 'Оберіть вид риби',
      'trips.filters.fish_type_all': 'Усі види',
      'trips.add.title': 'Новий виїзд',
      'trips.add.step1.title': 'Основна інформація',
      'trips.add.step2.title': 'Погода',
      'trips.add.step3.title': 'Спорядження',
      'trips.add.step4.title': 'Улов',
      'trips.add.step5.title': 'Нотатки',
      'trips.add.water_body': 'Водойма',
      'trips.add.water_body_hint': 'Оберіть водойму',
      'trips.add.new_water_body': 'Нова водойма',
      'trips.add.date': 'Дата',
      'trips.add.date_hint': '24.05.2026',
      'trips.add.start_time': 'Час початку',
      'trips.add.start_time_hint': '06:00',
      'trips.add.end_time': 'Час завершення',
      'trips.add.end_time_hint': '12:00',
      'trips.add.duration': 'Тривалість',
      'trips.add.temperature': 'Температура',
      'trips.add.conditions': 'Умови',
      'trips.add.conditions_hint': 'Оберіть умови погоди',
      'trips.add.wind': 'Вітер',
      'trips.add.pressure': 'Тиск',
      'trips.add.tackle': 'Спорядження',
      'trips.add.tackle_items': 'Снасті',
      'trips.add.tackle_popular': 'Популярні снасті',
      'trips.add.tackle_new': 'Нова снасть',
      'trips.add.tackle_show_all': 'Показати усі снасті',
      'trips.add.tackle_hide_all': 'Приховати усі снасті',
      'trips.add.tackle_type': 'Тип снасті',
      'trips.add.tackle_type_hint': 'Оберіть тип снасті',
      'trips.add.tackle_type_all': 'Усі типи',
      'trips.add.tackle_search': 'Пошук снасті',
      'trips.add.tackle_search_hint': 'Назва або модель снасті',
      'trips.add.tackle_no_match': 'Снасті за такими фільтрами не знайдено',
      'trips.add.tackle_none': 'Інших снастей ще не додано',
      'trips.add.catch': 'Улов',
      'trips.add.catch_add_fish': 'Додати рибу',
      'trips.add.catch_empty': 'Ще немає улову',
      'trips.add.catch_empty_sub':
          'Натисніть «Додати рибу», щоб записати перший улов',
      'trips.add.catch_photo': 'Фото риби',
      'trips.add.catch_change_photo': 'Змінити фото',
      'trips.add.catch_add_photo': 'Додати фото риби',
      'trips.add.catch_name': 'Назва риби',
      'trips.add.catch_name_hint': 'Наприклад, Щука',
      'trips.add.catch_weight': 'Вага',
      'trips.add.catch_weight_hint': 'кг',
      'trips.add.catch_length': 'Довжина',
      'trips.add.catch_length_hint': 'см',
      'trips.add.catch_time': 'Час лову',
      'trips.add.catch_time_hint': '08:15',
      'trips.add.catch_save': 'Додати улов',
      'trips.add.catch_save_editing': 'Зберегти зміни',
      'trips.add.notes': 'Нотатки',
      'trips.add.notes_hint':
          "Де клювало, на що, що варто пам'ятати наступного разу...",
      'trips.detail.weather': 'Погода',
      'trips.detail.tackle': 'Снасті',
      'trips.detail.catch': 'Улов',
      'trips.detail.notes': 'Нотатки',
      'trips.delete.title': 'Видалити виїзд?',
      'trips.delete.message': "Запис про виїзд, улов і пов'язані фотографії буде видалено без можливості відновлення.",
      'trips.delete.deleted': 'Виїзд видалено',
      'trips.error.time_future': 'Час не може бути пізнішим за зараз',
      'trips.month.jan': 'Січ',
      'trips.month.feb': 'Лют',
      'trips.month.mar': 'Бер',
      'trips.month.apr': 'Кві',
      'trips.month.may': 'Тра',
      'trips.month.jun': 'Черв',
      'trips.month.jul': 'Лип',
      'trips.month.aug': 'Серп',
      'trips.month.sep': 'Вер',
      'trips.month.oct': 'Жов',
      'trips.month.nov': 'Лис',
      'trips.month.dec': 'Гру',

      // --- Water bodies ---
      'water_bodies.title': 'Водойми',
      'water_bodies.subtitle': 'Місця, куди хочеться повертатися',
      'water_bodies.filter_title': 'Фільтр за типом',
      'water_bodies.filter_hint': 'Оберіть тип водойми',
      'water_bodies.filter_all': 'Усі типи',
      'water_bodies.count_record': '{count} запис',
      'water_bodies.count_records': '{count} записи',
      'water_bodies.count_records_many': '{count} записів',
      'water_bodies.add': 'Нова водойма',
      'water_bodies.add_editing': 'Редагувати водойму',
      'water_bodies.add_sub': 'Додайте улюблене місце до довідника',
      'water_bodies.add_editing_sub': 'Змініть дані та збережіть',
      'water_bodies.name': 'Назва',
      'water_bodies.name_hint': 'Наприклад, Озеро Синє',
      'water_bodies.type': 'Тип',
      'water_bodies.type_hint': 'Оберіть тип водойми',
      'water_bodies.location': 'Локація',
      'water_bodies.location_hint': 'Область або координати',
      'water_bodies.notes': 'Нотатки',
      'water_bodies.notes_hint': 'Особливості місця...',
      'water_bodies.save': 'Додати водойму',
      'water_bodies.save_editing': 'Зберегти зміни',
      'water_bodies.delete.title': 'Видалити водойму?',
      'water_bodies.delete.message':
          'Водойму буде видалено з довідника. Виїзди залишаться незмінними.',
      'water_bodies.delete.deleted': 'Водойму видалено з довідника',
      'water_bodies.error.name_required': 'Введіть назву водойми',
      'water_bodies.error.photo_upload': 'Помилка завантаження фото: {error}',
      'water_bodies.change_photo': 'Змінити фото',
      'water_bodies.saved_added': 'Нову водойму додано!',
      'water_bodies.saved_updated': 'Зміни збережено!',
      'water_bodies.type.more': 'Море',
      'water_bodies.type.lake': 'Озеро',
      'water_bodies.type.river': 'Річка',
      'water_bodies.type.river_bay': 'Річкова затока',
      'water_bodies.type.reservoir': 'Водосховище',
      'water_bodies.type.pond': 'Ставок',

      // --- Tackle ---
      'tackle.title': 'Снасті',
      'tackle.subtitle': 'Мій арсенал',
      'tackle.search': 'Пошук снасті',
      'tackle.add': 'Нова снасть',
      'tackle.add_editing': 'Редагувати снасть',
      'tackle.add_sub': 'Оберіть тип та введіть назву',
      'tackle.add_editing_sub': 'Змініть дані та збережіть',
      'tackle.category': 'Категорія',
      'tackle.name': 'Назва або модель',
      'tackle.name_hint': 'Напр., Спінінг Favorite X1 2.1м',
      'tackle.notes': "Нотатки (необов'язково)",
      'tackle.notes_hint': 'Характеристики, стан, особливості...',
      'tackle.save': 'Зберегти снасть',
      'tackle.save_editing': 'Зберегти зміни',
      'tackle.cancel': 'Скасувати',
      'tackle.error.name_required': 'Введіть назву снасті',
      'tackle.error.save_failed': 'Не вдалося зберегти снасть: {error}',
      'tackle.saved_added': 'Нову снасть додано до арсеналу!',
      'tackle.saved_updated': 'Снасть оновлено!',
      'tackle.deleted': 'Снасть видалено з довідника',
      'tackle.error.delete_failed': 'Не вдалося видалити снасть: {error}',
      'tackle.delete.title': 'Видалити снасть?',
      'tackle.delete.message': 'Снасть буде видалено з вашого довідника. Виїзди, де вона використовувалась, залишаться без змін.',
      'tackle.category.rod': 'Вудка',
      'tackle.category.reel': 'Котушка',
      'tackle.category.lure': 'Приманка',
      'tackle.category.bait': 'Наживка',
      'tackle.category.other': 'Інше',

      // --- Statistics ---
      'statistics.title': 'Статистика',
      'statistics.subtitle': 'Ваш сезон у цифрах',
      'statistics.activity': 'Активність виїздів',
      'statistics.activity_label': 'Виїзди',
      'statistics.best_water_body': 'Найкраща водойма',
      'statistics.best_water_body_catch': 'Загальний улов:',
      'statistics.species': 'Рекорди за видами',
      'statistics.species_trophies': 'Найвагоміші трофеї (особистий рекорд)',
      'statistics.period_week': 'Тиждень',
      'statistics.period_month': 'Місяць',
      'statistics.period_year': 'Рік',
      'statistics.period_all': 'Весь час',
      'statistics.period_week_label': 'Виїздів за тиждень',
      'statistics.period_week_subtitle': 'Виїзди за тиждень',
      'statistics.period_month_label': 'Виїздів за місяць',
      'statistics.period_month_subtitle': 'Виїзди за місяць',
      'statistics.period_year_label': 'Виїздів за рік',
      'statistics.period_year_subtitle': 'Виїзди за рік',
      'statistics.period_all_label': 'Виїздів за весь час',
      'statistics.period_all_subtitle': 'Виїзди за весь час',
      'statistics.period_year_to_date_label': 'Виїздів за поточний рік',
      'statistics.period_year_to_date_subtitle': 'Виїзди за поточний рік',
      'statistics.period_custom_label': 'Виїздів за {start} - {end}',
      'statistics.period_custom_subtitle': 'Активність: {start} - {end}',
      'statistics.no_trips': 'Немає виїздів',
      'statistics.no_catch': 'Без улову',
      'statistics.date_picker.cancel': 'СКАСУВАТИ',
      'statistics.date_picker.confirm': 'ОБРАТИ',
      'statistics.date_picker.help': 'ОБЕРІТЬ ПРОМІЖОК ДАТ',

      // --- Statistics weekdays ---
      'statistics.weekday.mon': 'Пн',
      'statistics.weekday.tue': 'Вт',
      'statistics.weekday.wed': 'Ср',
      'statistics.weekday.thu': 'Чт',
      'statistics.weekday.fri': 'Пт',
      'statistics.weekday.sat': 'Сб',
      'statistics.weekday.sun': 'Нд',
      'statistics.week_abbr': 'тиж',

      // --- Units ---
      'unit.kg': 'кг',
      'unit.cm': 'см',

      // --- Profile ---
      'profile.title': 'Профіль',
      'profile.subtitle': 'Налаштування та особисті дані',
      'profile.menu.more': 'Додатково',
      'profile.menu.tackle': 'Снасті',
      'profile.menu.statistics': 'Статистика',
      'profile.personal_data': 'Особисті дані',
      'profile.edit_profile': 'Редагувати профіль',
      'profile.phone': 'Телефон',
      'profile.editing_active': 'Редагування активне',
      'profile.not_specified': 'Не вказано',
      'profile.name': "Ім'я",
      'profile.email': 'Email',
      'profile.save': 'Зберегти',
      'profile.email_confirmation.title': 'Очікується підтвердження пошти',
      'profile.email_confirmation.message':
          'Перейдіть за посиланням у листі, надісланому на {email}.',
      'profile.password': 'Пароль',
      'profile.password_updated': 'Оновлено {time}',
      'profile.current_password': 'Поточний пароль',
      'profile.new_password': 'Новий пароль',
      'profile.confirm_password': 'Повторіть пароль',
      'profile.update_password': 'Оновити пароль',
      'profile.forgot_password': 'Забули пароль?',
      'profile.password_no_password_note': 'Для облікового запису без пароля використовуйте відновлення паролю через пошту.',
      'profile.current_password_hint': 'Ваш пароль',
      'profile.new_password_hint': 'Щонайменше 8 символів',
      'profile.confirm_password_hint': 'Паролі мають збігатися',
      'profile.logout': 'Вийти з профілю',
      'profile.language': 'Мова',
      'profile.language.uk': 'УКР',
      'profile.language.en': 'ENG',
      'settings.theme_light': 'Світла',
      'settings.theme_dark': 'Темна',
      'settings.app_settings': 'Налаштування застосунку',
      'settings.theme': 'Тема оформлення',
      'home.guest_name': 'Користувач',
      'home.default_initial': 'К',
      'statistics.best_catch': 'Найкращий улов:',
      'home.recent_trips': 'Останні виїзди',
      'home.recent_trips_sub': 'Ваші найсвіжіші пригоди на воді',
      'home.add_first_trip':
          'Додайте свій перший виїзд, щоб він тут з\'явився.',
      'home.no_catch': 'Без улову',
      'tackle.category.all': 'Усі',
      'profile.personal_data.community': 'У спільноті з {month} {year}',

      // --- Auth provider errors ---
      'auth.error.weak_password': 'Пароль занадто простий.',
      'auth.error.email_in_use': 'Ця пошта вже зареєстрована.',
      'auth.error.user_not_found': 'Користувача не знайдено.',
      'auth.error.wrong_password': 'Невірний пароль.',
      'auth.error.invalid_email': 'Невірна адреса електронної пошти.',
      'auth.error.user_disabled': 'Обліковий запис заблоковано.',
      'auth.error.too_many_requests': 'Занадто спроб. Спробуйте пізніше.',
      'auth.error.operation_not_allowed': 'Цей метод входу увімкнено.',
      'auth.error.requires_recent_login':
          'Потрібно нещодавно увійти в систему.',
      'auth.error.invalid_credential': 'Невірні облікові дані.',
      'auth.error.account_exists_with_different_credential':
          'Обліковий запис уже існує з іншими обліковими даними.',
      'auth.error.network': 'Помилка мережі. Спробуйте пізніше.',
      'auth.error.unknown': 'Сталася невідома помилка.',
      'auth.error.email_not_verified':
          'Пошту не підтверджено. Перевірте поштову скриньку.',
      'auth.error.email_already_in_use': 'Ця пошта вже використовується.',
      'auth.error.credential_already_in_use':
          "Цей обліковий запис уже пов'язаний з іншим користувачем.",
      'auth.error.invalid_verification_code': 'Невірний код підтвердження.',
      'auth.error.invalid_verification_id':
          'Невірний ідентифікатор підтвердження.',
      'auth.error.session_expired': 'Сесія закінчилася. Увійдіть знову.',
      'auth.error.token_expired': 'Токен закінчився. Увійдіть знову.',
      'auth.error.user_mismatch': 'Користувач не співпадає.',
      'auth.error.provider_error': 'Помилка провайдера автентифікації.',
      'auth.error.email_change_requires_password':
          'Потрібен пароль для зміни пошти.',
      'auth.error.email_change_recent':
          'Пошту вже змінено нещодавно. Спробуйте пізніше.',

      // --- Snackbars / messages ---
      'snack.error.generic': 'Сталася помилка.',
      'snack.error.network': 'Помилка мережі. Спробуйте пізніше.',
      'snack.error.not_authenticated': 'Ви не авторизовані.',
      'snack.error.permission_denied': 'Доступ заборонено.',
      'snack.error.not_found': 'Не знайдено.',
      'snack.error.already_exists': 'Таке вже існує.',
      'snack.error.invalid_data': 'Некоректні дані.',
      'snack.success.saved': 'Збережено!',
      'snack.success.deleted': 'Видалено.',
      'snack.success.updated': 'Оновлено!',
      'snack.success.added': 'Додано!',

      // --- Validation ---
      'validation.required': 'Будь ласка, введіть {field}',
      'validation.email_required': 'Будь ласка, введіть Email',
      'validation.email_invalid': 'Введіть коректну адресу електронної пошти.',
      'validation.password_required': 'Будь ласка, введіть пароль',
      'validation.password_min': 'Пароль має містити щонайменше {min} символів',
      'validation.confirm_required': 'Будь ласка, підтвердіть пароль',
      'validation.password_mismatch': 'Паролі не збігаються',
      'validation.phone_invalid':
          'Номер телефону має містити 9 цифр після коду +380',

      // --- Splash ---
      'splash.tagline': 'ВАШ РИБАЛЬСЬКИЙ ЩОДЕННИК',
      'splash.title_part1': 'Щоденник',
      'splash.title_part2': 'риболовлі',
      'splash.subtitle': 'Улови · Водойми · Спогади',
      'splash.loading': 'Завантаження...',
      'relative.just_now': 'щойно',
      'relative.ago': 'тому',
      'relative.minute_one': 'хвилина',
      'relative.minute_few': 'хвилини',
      'relative.minute_many': 'хвилин',
      'relative.hour_one': 'годину',
      'relative.hour_few': 'години',
      'relative.hour_many': 'годин',
      'relative.day_one': 'день',
      'relative.day_few': 'дні',
      'relative.day_many': 'днів',
      'relative.month_one': 'місяць',
      'relative.month_few': 'місяці',
      'relative.month_many': 'місяців',
      'relative.year_one': 'рік',
      'relative.year_few': 'роки',
      'relative.year_many': 'років',

      // --- Trip counters ---
      'trip_count_one': 'виїзд',
      'trip_count_few': 'виїзди',
      'trip_count_many': 'виїздів',

      // --- Water body counters ---
      'water_body_count_one': 'запис',
      'water_body_count_few': 'записи',
      'water_body_count_many': 'записів',

      // --- Catch counters ---
      'catch_count_one': 'риба',
      'catch_count_few': 'риби',
      'catch_count_many': 'риб',

      // --- Weather options ---
      'weather.sunny': 'Сонячно',
      'weather.cloudy': 'Хмарно',
      'weather.rainy': 'Дощ',
      'weather.windy': 'Вітряно',
      'weather.foggy': 'Туман',

      // --- Duration ---
      'duration.hour': 'год',
      'duration.minute': 'хв',

      // --- Trips screen ---
      'trips.my_trips': 'Мої виїзди',
      'trips.subtitle': 'Усі рибальські історії в одному місці',
      'trips.filters_active': 'фільтри активні',
      'trips.back_to_list': 'До списку виїздів',
      'trips.edit_trip': 'Редагувати виїзд',
      'trips.add_trip_desc': 'Збережіть деталі та спогади про риболовлю',

      // --- Add trip screen ---
      'trips.add.save_trip': 'Зберегти виїзд',
      'trips.add.save_changes': 'Зберегти зміни',
      'trips.error.end_time_after_start':
          'Час закінчення має бути пізніше за час початку',
      'trips.error.date_not_future':
          'Дата та час початку не можуть бути в майбутньому',
      'trips.error.save_failed': 'Не вдалося зберегти виїзд: {error}',

      // --- Tackle screen ---
      'tackle.subtitle_desc': 'Ваше спорядження завжди під рукою',

      // --- Tackle step ---
      'tackle.step.selected': '{count} вибрано',

      // --- Statistics ---
      'statistics.loading': 'Завантаження улову...',

      // --- Profile ---
      'forgot_password.title': 'Скидання паролю',
      'forgot_password.subtitle': 'Введіть свою електронну пошту, і ми надішлемо посилання для скидання паролю',
      'forgot_password.error_invalid': 'Введіть коректну електронну пошту',

      // --- Password confirmation ---
      'password_confirm.title': 'Підтвердіть зміну Email',
      'password_confirm.label': 'Пароль від акаунта',
      'password_confirm.hint': 'Введіть поточний пароль',
      'password_confirm.tooltip_show': 'Показати пароль',
      'password_confirm.tooltip_hide': 'Приховати пароль',
      'password_confirm.confirm': 'Підтвердити',

      // --- Photo picker ---
      'photo_picker.title': 'Вибрати фото',
      'photo_picker.subtitle': 'Зробіть фото або виберіть з галереї',
      'photo_picker.camera': 'Камера',
      'photo_picker.gallery': 'Галерея',
      'photo_picker.url_label': 'Посилання на аватар',
      'photo_picker.set_avatar': 'Встановити аватар',
      'photo_picker.reset': 'Скинути',
      'photo_picker.error_select':
          'Не вдалося обрати зображення. Спробуйте ще раз.',
      'photo_picker.error_upload':
          'Не вдалося завантажити фото. Спробуйте ще раз.',
      'photo_picker.error_url':
          'Введіть коректне посилання, що починається з https://',
      'photo_picker.avatar_hint': 'example.com/avatar.jpg',
      'preview': 'Попередній перегляд',

      // --- Month genitive (родовий відмінок для «У спільноті з місяця року») ---
      'months_genitive.jan': 'січня',
      'months_genitive.feb': 'лютого',
      'months_genitive.mar': 'березня',
      'months_genitive.apr': 'квітня',
      'months_genitive.may': 'травня',
      'months_genitive.jun': 'червня',
      'months_genitive.jul': 'липня',
      'months_genitive.aug': 'серпня',
      'months_genitive.sep': 'вересня',
      'months_genitive.oct': 'жовтня',
      'months_genitive.nov': 'листопада',
      'months_genitive.dec': 'грудня',

      // --- Catch dialog ---
      'catch.edit_title': 'Редагувати улов',
      'catch.add_title': 'Додати рибу до улову',
      'catch.fill_data': 'Заповніть дані про улов',
      'catch.error.name_required': 'Введіть назву риби',
      'catch.error.weight_invalid':
          'Вага має бути числом (наприклад, 5 або 5,5)',
      'catch.error.length_invalid':
          'Довжина має бути числом (наприклад, 30 або 30,5)',
      'catch.error.time_range':
          'Час лову має бути в межах часу виїзду ({start}–{end})',

      // --- Personal data ---
      'personal_data.name_hint': 'Ваше ім\'я',

      // --- Trip detail ---
      'trips.detail.no_tackle': 'Снастей ще не додано',
      'trips.detail.no_catch': 'Улов не додано',
      'trips.detail.no_notes': 'Нотаток ще немає',
    },
    'en': {
      // --- General / navigation ---
      'app.title': 'Fishing Log',
      'nav.home': 'Home',
      'nav.trips': 'Trips',
      'nav.water_bodies': 'Water Bodies',
      'nav.profile': 'Profile',
      'back': 'Back',
      'save': 'Save',
      'cancel': 'Cancel',
      'edit': 'Edit',
      'delete': 'Delete',
      'add': 'Add',
      'search': 'Search',
      'no_options': 'No options',
      'apply': 'Apply',
      'reset': 'Reset',

      // --- Auth ---
      'auth.login.title': 'Sign in to your account',
      'auth.login.email': 'Email',
      'auth.login.password': 'Password',
      'auth.login.button': 'Sign in',
      'auth.login.no_account': "Don't have an account? ",
      'auth.login.signup': 'Sign up',
      'auth.login.forgot_password': 'Forgot password?',
      'auth.login.welcome': 'Welcome back',
      'auth.login.subtitle': 'Sign in to continue keeping your fishing log',
      'auth.login.password_hint': 'At least 8 characters',
      'auth.error.auth_failed': 'Authentication error',

      'auth.register.title': 'Create an account',
      'auth.register.subtitle': 'Start saving your fishing stories',
      'auth.register.name': 'Name',
      'auth.register.name_hint': 'Your name',
      'auth.register.email': 'Email',
      'auth.register.password': 'Password',
      'auth.register.confirm_password': 'Confirm password',
      'auth.register.confirm_password_hint': 'Repeat password',
      'auth.register.button': 'Sign up',
      'auth.register.has_account': 'Already have an account? ',
      'auth.register.login': 'Sign in',
      'auth.error.registration_failed': 'Registration error',
      'auth.email_verification_sent': 'Email confirmation letter sent to {email}. Please confirm the address before logging in.',

      'auth.forgot_password.title': 'Password recovery',
      'auth.forgot_password.email_label': 'Email',
      'auth.forgot_password.email_hint': 'Enter your email...',
      'auth.forgot_password.send': 'Send link',
      'auth.forgot_password.cancel': 'Cancel',
      'auth.forgot_password.subtitle': 'Enter your email and we will send you a link to open the app for password reset',
      'auth.password_reset_sent': 'Password reset link has been sent to your email. Open the letter and follow the link.',
      'auth.error.password_reset_failed': 'Password reset error',

      // --- Home screen ---
      'home.greeting': 'Hello, {name}!',
      'home.greeting_guest': 'Hello, User!',
      'home.day_wish': 'Have a great fishing day!',
      'home.arsenal': 'My Arsenal',
      'home.arsenal_sub': 'Tackle at hand',
      'home.no_tackle': 'No tackle yet',
      'home.arsenal_add_first': 'Add your first tackle in the Tackle section, and it will appear here.',
      'home.arsenal_all': 'All arsenal',
      'home.season_stats': 'Season Statistics',
      'home.season_stats_sub': 'Trips for the season',
      'home.season_stats_subtitle': 'Your achievements and catch dynamics',
      'home.total_catch': 'TOTAL CATCH',
      'home.best_trophy': 'BEST TROPHY',
      'home.detailed_stats': 'Detailed Statistics',

      // --- Trips ---
      'trips.title': 'Trips',
      'trips.empty': 'No trips yet',
      'trips.empty_sub': 'Add your first trip to get started',
      'trips.add_trip': 'Add trip',
      'trips.filters.title': 'Trip filters',
      'trips.filters.sub': 'Showing all trips',
      'trips.filters.expanded_sub': 'Choose the desired parameters',
      'trips.filters.water_body': 'Water body',
      'trips.filters.water_body_hint': 'Choose water body',
      'trips.filters.water_body_all': 'All water bodies',
      'trips.filters.period': 'Period',
      'trips.filters.period_hint': 'Choose period',
      'trips.filters.period_week': 'This week',
      'trips.filters.period_month': 'This month',
      'trips.filters.period_year': 'This year',
      'trips.filters.period_all': 'All time',
      'trips.filters.period_custom': 'From {start} to {end}',
      'trips.filters.fish_type': 'Fish species',
      'trips.filters.fish_type_hint': 'Choose fish species',
      'trips.filters.fish_type_all': 'All species',
      'trips.add.title': 'New trip',
      'trips.add.step1.title': 'Basic info',
      'trips.add.step2.title': 'Weather',
      'trips.add.step3.title': 'Tackle',
      'trips.add.step4.title': 'Catch',
      'trips.add.step5.title': 'Notes',
      'trips.add.water_body': 'Water body',
      'trips.add.water_body_hint': 'Choose water body',
      'trips.add.new_water_body': 'New water body',
      'trips.add.date': 'Date',
      'trips.add.date_hint': '24.05.2026',
      'trips.add.start_time': 'Start time',
      'trips.add.start_time_hint': '06:00',
      'trips.add.end_time': 'End time',
      'trips.add.end_time_hint': '12:00',
      'trips.add.duration': 'Duration',
      'trips.add.temperature': 'Temperature',
      'trips.add.conditions': 'Conditions',
      'trips.add.conditions_hint': 'Choose weather conditions',
      'trips.add.wind': 'Wind',
      'trips.add.pressure': 'Pressure',
      'trips.add.tackle': 'Tackle',
      'trips.add.tackle_items': 'Tackle items',
      'trips.add.tackle_popular': 'Popular tackle',
      'trips.add.tackle_new': 'New tackle',
      'trips.add.tackle_show_all': 'Show all tackle',
      'trips.add.tackle_hide_all': 'Hide all tackle',
      'trips.add.tackle_type': 'Tackle type',
      'trips.add.tackle_type_hint': 'Choose tackle type',
      'trips.add.tackle_type_all': 'All types',
      'trips.add.tackle_search': 'Search tackle',
      'trips.add.tackle_search_hint': 'Name or tackle model',
      'trips.add.tackle_no_match': 'No tackle matches these filters',
      'trips.add.tackle_none': 'No other tackle added yet',
      'trips.add.catch': 'Catch',
      'trips.add.catch_add_fish': 'Add fish',
      'trips.add.catch_empty': 'No catch yet',
      'trips.add.catch_empty_sub': 'Tap "Add fish" to record your first catch',
      'trips.add.catch_photo': 'Fish photo',
      'trips.add.catch_change_photo': 'Change photo',
      'trips.add.catch_add_photo': 'Add fish photo',
      'trips.add.catch_name': 'Fish name',
      'trips.add.catch_name_hint': 'e.g. Pike',
      'trips.add.catch_weight': 'Weight',
      'trips.add.catch_weight_hint': 'kg',
      'trips.add.catch_length': 'Length',
      'trips.add.catch_length_hint': 'cm',
      'trips.add.catch_time': 'Catch time',
      'trips.add.catch_time_hint': '08:15',
      'trips.add.catch_save': 'Add catch',
      'trips.add.catch_save_editing': 'Save changes',
      'trips.add.notes': 'Notes',
      'trips.add.notes_hint':
          'Where it bit, on what, worth remembering next time...',
      'trips.detail.weather': 'Weather',
      'trips.detail.tackle': 'Tackle',
      'trips.detail.catch': 'Catch',
      'trips.detail.notes': 'Notes',
      'trips.delete.title': 'Delete trip?',
      'trips.delete.message': 'The trip record, catch, and related photos will be deleted without possibility of recovery.',
      'trips.delete.deleted': 'Trip deleted',
      'trips.error.time_future': 'Time cannot be later than now',
      'trips.month.jan': 'Jan',
      'trips.month.feb': 'Feb',
      'trips.month.mar': 'Mar',
      'trips.month.apr': 'Apr',
      'trips.month.may': 'May',
      'trips.month.jun': 'Jun',
      'trips.month.jul': 'Jul',
      'trips.month.aug': 'Aug',
      'trips.month.sep': 'Sep',
      'trips.month.oct': 'Oct',
      'trips.month.nov': 'Nov',
      'trips.month.dec': 'Dec',

      // --- Water bodies ---
      'water_bodies.title': 'Water Bodies',
      'water_bodies.subtitle': 'Places you want to return to',
      'water_bodies.filter_title': 'Filter by type',
      'water_bodies.filter_hint': 'Choose water body type',
      'water_bodies.filter_all': 'All types',
      'water_bodies.count_record': '{count} record',
      'water_bodies.count_records': '{count} records',
      'water_bodies.count_records_many': '{count} records',
      'water_bodies.add': 'New water body',
      'water_bodies.add_editing': 'Edit water body',
      'water_bodies.add_sub': 'Add your favorite place to the directory',
      'water_bodies.add_editing_sub': 'Change data and save',
      'water_bodies.name': 'Name',
      'water_bodies.name_hint': 'e.g. Blue Lake',
      'water_bodies.type': 'Type',
      'water_bodies.type_hint': 'Choose water body type',
      'water_bodies.location': 'Location',
      'water_bodies.location_hint': 'Region or coordinates',
      'water_bodies.notes': 'Notes',
      'water_bodies.notes_hint': 'Place features...',
      'water_bodies.save': 'Add water body',
      'water_bodies.save_editing': 'Save changes',
      'water_bodies.delete.title': 'Delete water body?',
      'water_bodies.delete.message': 'The water body will be removed from the directory. Trips remain unchanged.',
      'water_bodies.delete.deleted': 'Water body removed from directory',
      'water_bodies.error.name_required': 'Enter the water body name',
      'water_bodies.error.photo_upload': 'Photo upload error: {error}',
      'water_bodies.change_photo': 'Change photo',
      'water_bodies.saved_added': 'New water body added!',
      'water_bodies.saved_updated': 'Water body updated!',
      'water_bodies.type.more': 'Sea',
      'water_bodies.type.lake': 'Lake',
      'water_bodies.type.river': 'River',
      'water_bodies.type.river_bay': 'River bay',
      'water_bodies.type.reservoir': 'Reservoir',
      'water_bodies.type.pond': 'Pond',

      // --- Tackle ---
      'tackle.title': 'Tackle',
      'tackle.subtitle': 'My Arsenal',
      'tackle.search': 'Search tackle',
      'tackle.add': 'New tackle',
      'tackle.add_editing': 'Edit tackle',
      'tackle.add_sub': 'Choose type and enter name',
      'tackle.add_editing_sub': 'Change data and save',
      'tackle.category': 'Category',
      'tackle.name': 'Name or model',
      'tackle.name_hint': 'e.g. Favorite X1 2.1m spinning rod',
      'tackle.notes': 'Notes (optional)',
      'tackle.notes_hint': 'Characteristics, condition, features...',
      'tackle.save': 'Save tackle',
      'tackle.save_editing': 'Save changes',
      'tackle.cancel': 'Cancel',
      'tackle.error.name_required': 'Enter tackle name',
      'tackle.error.save_failed': 'Failed to save tackle: {error}',
      'tackle.saved_added': 'New tackle added to arsenal!',
      'tackle.saved_updated': 'Tackle updated!',
      'tackle.deleted': 'Tackle removed from directory',
      'tackle.error.delete_failed': 'Failed to delete tackle: {error}',
      'tackle.delete.title': 'Delete tackle?',
      'tackle.delete.message': 'Tackle will be removed from your directory. Trips where it was used remain unchanged.',
      'tackle.category.rod': 'Rod',
      'tackle.category.reel': 'Reel',
      'tackle.category.lure': 'Lure',
      'tackle.category.bait': 'Bait',
      'tackle.category.other': 'Other',

      // --- Statistics ---
      'statistics.title': 'Statistics',
      'statistics.subtitle': 'Your season in numbers',
      'statistics.activity': 'Trip activity',
      'statistics.activity_label': 'Trips',
      'statistics.best_water_body': 'Best water body',
      'statistics.best_water_body_catch': 'Total catch:',
      'statistics.species': 'Records by species',
      'statistics.species_trophies': 'Heaviest trophies (personal record)',
      'statistics.period_week': 'Week',
      'statistics.period_month': 'Month',
      'statistics.period_year': 'Year',
      'statistics.period_all': 'All time',
      'statistics.period_week_label': 'Trips for the week',
      'statistics.period_week_subtitle': 'Trips for the week',
      'statistics.period_month_label': 'Trips for the month',
      'statistics.period_month_subtitle': 'Trips for the month',
      'statistics.period_year_label': 'Trips for the year',
      'statistics.period_year_subtitle': 'Trips for the year',
      'statistics.period_all_label': 'Trips for all time',
      'statistics.period_all_subtitle': 'Trips for all time',
      'statistics.period_year_to_date_label': 'Trips for current year',
      'statistics.period_year_to_date_subtitle': 'Trips for current year',
      'statistics.period_custom_label': 'Trips for {start} - {end}',
      'statistics.period_custom_subtitle': 'Activity: {start} - {end}',
      'statistics.no_trips': 'No trips',
      'statistics.no_catch': 'No catch',
      'statistics.date_picker.cancel': 'CANCEL',
      'statistics.date_picker.confirm': 'SELECT',
      'statistics.date_picker.help': 'SELECT DATE RANGE',

      // --- Statistics weekdays ---
      'statistics.weekday.mon': 'Mon',
      'statistics.weekday.tue': 'Tue',
      'statistics.weekday.wed': 'Wed',
      'statistics.weekday.thu': 'Thu',
      'statistics.weekday.fri': 'Fri',
      'statistics.weekday.sat': 'Sat',
      'statistics.weekday.sun': 'Sun',
      'statistics.week_abbr': 'wk',

      // --- Units ---
      'unit.kg': 'kg',
      'unit.cm': 'cm',

      // --- Profile ---
      'profile.title': 'Profile',
      'profile.subtitle': 'Settings and personal data',
      'profile.menu.more': 'More',
      'profile.menu.tackle': 'Tackle',
      'profile.menu.statistics': 'Statistics',
      'profile.personal_data': 'Personal data',
      'profile.edit_profile': 'Edit profile',
      'profile.phone': 'Phone',
      'profile.editing_active': 'Editing active',
      'profile.not_specified': 'Not specified',
      'profile.name': 'Name',
      'profile.email': 'Email',
      'profile.save': 'Save',
      'profile.email_confirmation.title': 'Email confirmation pending',
      'profile.email_confirmation.message':
          'Follow the link in the email sent to {email}.',
      'profile.password': 'Password',
      'profile.password_updated': 'Updated {time}',
      'profile.current_password': 'Current password',
      'profile.new_password': 'New password',
      'profile.confirm_password': 'Confirm password',
      'profile.update_password': 'Update password',
      'profile.forgot_password': 'Forgot password?',
      'profile.password_no_password_note':
          'For accounts without a password, use password recovery via email.',
      'profile.current_password_hint': 'Your password',
      'profile.new_password_hint': 'At least 8 characters',
      'profile.confirm_password_hint': 'Passwords must match',
      'profile.logout': 'Log out',
      'profile.language': 'Language',
      'profile.language.uk': 'УКР',
      'profile.language.en': 'ENG',
      'settings.theme_light': 'Light',
      'settings.theme_dark': 'Dark',
      'settings.app_settings': 'App Settings',
      'settings.theme': 'Theme',
      'home.guest_name': 'User',
      'home.default_initial': 'U',
      'statistics.best_catch': 'Best catch:',
      'home.recent_trips': 'Recent trips',
      'home.recent_trips_sub': 'Your freshest adventures on the water',
      'home.add_first_trip': 'Add your first trip for it to appear here.',
      'home.no_catch': 'No catch',
      'tackle.category.all': 'All',
      'profile.personal_data.community':
          'In the community since {month} {year}',

      // --- Auth provider errors ---
      'auth.error.weak_password': 'Password is too weak.',
      'auth.error.email_in_use': 'This email is already registered.',
      'auth.error.user_not_found': 'User not found.',
      'auth.error.wrong_password': 'Wrong password.',
      'auth.error.invalid_email': 'Invalid email address.',
      'auth.error.user_disabled': 'Account is blocked.',
      'auth.error.too_many_requests': 'Too many attempts. Try again later.',
      'auth.error.operation_not_allowed': 'This sign-in method is enabled.',
      'auth.error.requires_recent_login': 'You need to sign in again recently.',
      'auth.error.invalid_credential': 'Invalid credentials.',
      'auth.error.account_exists_with_different_credential':
          'An account already exists with different credentials.',
      'auth.error.network': 'Network error. Try again later.',
      'auth.error.unknown': 'An unknown error occurred.',
      'auth.error.email_not_verified': 'Email not verified. Check your inbox.',
      'auth.error.email_already_in_use': 'This email is already in use.',
      'auth.error.credential_already_in_use':
          'This account is already linked to another user.',
      'auth.error.invalid_verification_code': 'Invalid verification code.',
      'auth.error.invalid_verification_id': 'Invalid verification ID.',
      'auth.error.session_expired': 'Session expired. Sign in again.',
      'auth.error.token_expired': 'Token expired. Sign in again.',
      'auth.error.user_mismatch': 'User mismatch.',
      'auth.error.provider_error': 'Authentication provider error.',
      'auth.error.email_change_requires_password':
          'Password required to change email.',
      'auth.error.email_change_recent':
          'Email was recently changed. Try again later.',

      // --- Snackbars / messages ---
      'snack.error.generic': 'An error occurred.',
      'snack.error.network': 'Network error. Try again later.',
      'snack.error.not_authenticated': 'You are not authenticated.',
      'snack.error.permission_denied': 'Access denied.',
      'snack.error.not_found': 'Not found.',
      'snack.error.already_exists': 'Already exists.',
      'snack.error.invalid_data': 'Invalid data.',
      'snack.success.saved': 'Saved!',
      'snack.success.deleted': 'Deleted!',
      'snack.success.updated': 'Updated!',
      'snack.success.added': 'Added!',

      // --- Validation ---
      'validation.required': 'Please enter {field}',
      'validation.email_required': 'Please enter Email',
      'validation.email_invalid': 'Please enter a valid email address.',
      'validation.password_required': 'Please enter your password',
      'validation.password_min': 'Password must be at least {min} characters',
      'validation.confirm_required': 'Please confirm your password',
      'validation.password_mismatch': 'Passwords do not match',
      'validation.phone_invalid':
          'Phone number must contain 9 digits after +380 code',

      // --- Splash ---
      'splash.tagline': 'YOUR FISHING LOG',
      'splash.title_part1': 'Fishing',
      'splash.title_part2': 'Log',
      'splash.subtitle': 'Catches · Water Bodies · Memories',
      'splash.loading': 'Loading...',
      'relative.just_now': 'just now',
      'relative.ago': 'ago',
      'relative.minute_one': 'minute',
      'relative.minute_few': 'minutes',
      'relative.minute_many': 'minutes',
      'relative.hour_one': 'hour',
      'relative.hour_few': 'hours',
      'relative.hour_many': 'hours',
      'relative.day_one': 'day',
      'relative.day_few': 'days',
      'relative.day_many': 'days',
      'relative.month_one': 'month',
      'relative.month_few': 'months',
      'relative.month_many': 'months',
      'relative.year_one': 'year',
      'relative.year_few': 'years',
      'relative.year_many': 'years',

      // --- Trip counters ---
      'trip_count_one': 'trip',
      'trip_count_few': 'trips',
      'trip_count_many': 'trips',

      // --- Water body counters ---
      'water_body_count_one': 'record',
      'water_body_count_few': 'records',
      'water_body_count_many': 'records',

      // --- Catch counters ---
      'catch_count_one': 'fish',
      'catch_count_few': 'fish',
      'catch_count_many': 'fish',

      // --- Weather options ---
      'weather.sunny': 'Sunny',
      'weather.cloudy': 'Cloudy',
      'weather.rainy': 'Rainy',
      'weather.windy': 'Windy',
      'weather.foggy': 'Foggy',

      // --- Duration ---
      'duration.hour': 'hr',
      'duration.minute': 'min',

      // --- Trips screen ---
      'trips.my_trips': 'My trips',
      'trips.subtitle': 'All fishing stories in one place',
      'trips.filters_active': 'filters active',
      'trips.back_to_list': 'Back to trips list',
      'trips.edit_trip': 'Edit trip',
      'trips.add_trip_desc': 'Save trip details and memories',

      // --- Add trip screen ---
      'trips.add.save_trip': 'Save trip',
      'trips.add.save_changes': 'Save changes',
      'trips.error.end_time_after_start':
          'End time must be later than start time',
      'trips.error.date_not_future':
          'Start date and time cannot be in the future',
      'trips.error.save_failed': 'Failed to save trip: {error}',

      // --- Tackle screen ---
      'tackle.subtitle_desc': 'Your tackle is always at hand',

      // --- Tackle step ---
      'tackle.step.selected': '{count} selected',

      // --- Statistics ---
      'statistics.loading': 'Loading catch...',

      // --- Profile ---
      'forgot_password.title': 'Password reset',
      'forgot_password.subtitle': 'Enter your email address, and we will send you a link to reset your password',
      'forgot_password.error_invalid': 'Enter a valid email address',

      // --- Password confirmation ---
      'password_confirm.title': 'Confirm email change',
      'password_confirm.label': 'Account password',
      'password_confirm.hint': 'Enter your current password',
      'password_confirm.tooltip_show': 'Show password',
      'password_confirm.tooltip_hide': 'Hide password',
      'password_confirm.confirm': 'Confirm',

      // --- Photo picker ---
      'photo_picker.title': 'Choose photo',
      'photo_picker.subtitle': 'Take a photo or choose from gallery',
      'photo_picker.camera': 'Camera',
      'photo_picker.gallery': 'Gallery',
      'photo_picker.url_label': 'Avatar link',
      'photo_picker.set_avatar': 'Set avatar',
      'photo_picker.reset': 'Reset',
      'photo_picker.error_select': 'Failed to select image. Try again.',
      'photo_picker.error_upload': 'Failed to upload photo. Try again.',
      'photo_picker.error_url': 'Enter a valid link starting with https://',
      'photo_picker.avatar_hint': 'example.com/avatar.jpg',
      'preview': 'Preview',

      // --- Month genitive (genitive case for 'In the community since Month Year') ---
      'months_genitive.jan': 'January',
      'months_genitive.feb': 'February',
      'months_genitive.mar': 'March',
      'months_genitive.apr': 'April',
      'months_genitive.may': 'May',
      'months_genitive.jun': 'June',
      'months_genitive.jul': 'July',
      'months_genitive.aug': 'August',
      'months_genitive.sep': 'September',
      'months_genitive.oct': 'October',
      'months_genitive.nov': 'November',
      'months_genitive.dec': 'December',

      // --- Catch dialog ---
      'catch.edit_title': 'Edit catch',
      'catch.add_title': 'Add fish to catch',
      'catch.fill_data': 'Fill in catch data',
      'catch.error.name_required': 'Enter fish name',
      'catch.error.weight_invalid': 'Weight must be a number (e.g. 5 or 5.5)',
      'catch.error.length_invalid': 'Length must be a number (e.g. 30 or 30.5)',
      'catch.error.time_range':
          'Catch time must be within trip time ({start}–{end})',

      // --- Personal data ---
      'personal_data.name_hint': 'Your name',

      // --- Trip detail ---
      'trips.detail.no_tackle': 'No tackle added yet',
      'trips.detail.no_catch': 'No catch added',
      'trips.detail.no_notes': 'No notes yet',
    },
  };

  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Переклад ключа з підтримкою простих плейсхолдерів у вигляді {name}.
  String t(String key, [Map<String, String>? params]) {
    final lang = locale.languageCode;
    final strings = _translations[lang] ?? _translations['uk']!;
    var text = strings[key] ?? _translations['uk']![key] ?? key;
    if (params != null) {
      text = params.entries.fold(text, (acc, entry) {
        return acc.replaceAll('{${entry.key}}', entry.value);
      });
    }
    return text;
  }

  /// М kısa назви місяця за мовою (скорочена форма для виїздів).
  String monthShort(int month) {
    return t('trips.month.${_monthKey(month)}');
  }

  static String _monthKey(int month) {
    switch (month) {
      case 1:
        return 'jan';
      case 2:
        return 'feb';
      case 3:
        return 'mar';
      case 4:
        return 'apr';
      case 5:
        return 'may';
      case 6:
        return 'jun';
      case 7:
        return 'jul';
      case 8:
        return 'aug';
      case 9:
        return 'sep';
      case 10:
        return 'oct';
      case 11:
        return 'nov';
      case 12:
        return 'dec';
      default:
        return 'jan';
    }
  }
}

/// Делегат локалізації для AppLocalizations.
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['uk', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant AppLocalizationsDelegate old) => false;
}

/// Підтримувані мови додатка.
const List<Locale> supportedLocales = [Locale('uk'), Locale('en')];
