.pragma library

// The words Koi Pond Lock adds to Omarchy's lock screen, in every language
// Omarchy ships; Omarchy's own lock strings still come from its catalogs.
// A language code is looked up whole (pt-BR, zh-TW), then by its first part
// (es-MX reads es), then English. %1 in after is a duration that seconds or
// minutes wrote; in those it is the number.

var strings = {
  "en": { after: "Screen off after %1", stays: "Screen stays on", title: "Turn the screen off after", never: "never", hint: "Tip: click here to choose when the screen turns off.", seconds: "%1 s", minutes: "%1 min" },
  "ar": { after: "تنطفئ الشاشة بعد %1", stays: "تبقى الشاشة مضاءة", title: "إطفاء الشاشة بعد", never: "أبدًا", hint: "تلميح: انقر هنا لاختيار وقت انطفاء الشاشة.", seconds: "%1 ث", minutes: "%1 د" },
  "bg": { after: "Екранът се изключва след %1", stays: "Екранът остава включен", title: "Изключване на екрана след", never: "никога", hint: "Съвет: щракнете тук, за да изберете кога да се изключва екранът.", seconds: "%1 сек", minutes: "%1 мин" },
  "bn": { after: "%1 পরে স্ক্রিন বন্ধ হবে", stays: "স্ক্রিন চালু থাকবে", title: "স্ক্রিন বন্ধের সময়:", never: "কখনও না", hint: "টিপ: স্ক্রিন কখন বন্ধ হবে তা বেছে নিতে এখানে ক্লিক করুন।", seconds: "%1 সে.", minutes: "%1 মি." },
  "ca": { after: "La pantalla s'apaga després de %1", stays: "La pantalla es manté encesa", title: "Apaga la pantalla després de", never: "mai", hint: "Consell: feu clic aquí per triar quan s'apaga la pantalla.", seconds: "%1 s", minutes: "%1 min" },
  "cs": { after: "Obrazovka se vypne po %1", stays: "Obrazovka zůstane zapnutá", title: "Vypnout obrazovku po", never: "nikdy", hint: "Tip: kliknutím sem zvolíte, kdy se obrazovka vypne.", seconds: "%1 s", minutes: "%1 min" },
  "da": { after: "Skærmen slukker efter %1", stays: "Skærmen forbliver tændt", title: "Sluk skærmen efter", never: "aldrig", hint: "Tip: klik her for at vælge, hvornår skærmen slukker.", seconds: "%1 s", minutes: "%1 min" },
  "de": { after: "Bildschirm aus nach %1", stays: "Bildschirm bleibt an", title: "Bildschirm ausschalten nach", never: "nie", hint: "Tipp: Hier klicken, um festzulegen, wann sich der Bildschirm ausschaltet.", seconds: "%1 s", minutes: "%1 min" },
  "el": { after: "Η οθόνη σβήνει μετά από %1", stays: "Η οθόνη μένει αναμμένη", title: "Σβήσιμο οθόνης μετά από", never: "ποτέ", hint: "Συμβουλή: κάντε κλικ εδώ για να επιλέξετε πότε θα σβήνει η οθόνη.", seconds: "%1 δευτ.", minutes: "%1 λεπ." },
  "es": { after: "La pantalla se apaga después de %1", stays: "Pantalla siempre encendida", title: "Apagar la pantalla después de", never: "nunca", hint: "Consejo: haz clic aquí para elegir cuándo se apaga la pantalla.", seconds: "%1 s", minutes: "%1 min" },
  "et": { after: "Ekraan lülitub välja %1 pärast", stays: "Ekraan jääb sisse", title: "Ekraani väljalülitamise aeg:", never: "mitte kunagi", hint: "Vihje: klõpsa siin, et valida, millal ekraan välja lülitub.", seconds: "%1 s", minutes: "%1 min" },
  "fa": { after: "خاموش شدن صفحه پس از %1", stays: "صفحه روشن می‌ماند", title: "خاموش کردن صفحه پس از", never: "هرگز", hint: "نکته: برای انتخاب زمان خاموش شدن صفحه اینجا کلیک کنید.", seconds: "%1 ثانیه", minutes: "%1 دقیقه" },
  "fi": { after: "Näyttö sammuu %1 kuluttua", stays: "Näyttö pysyy päällä", title: "Näytön sammutusaika:", never: "ei koskaan", hint: "Vinkki: napsauta tästä valitaksesi, milloin näyttö sammuu.", seconds: "%1 s", minutes: "%1 min" },
  "fil": { after: "Mamamatay ang screen pagkalipas ng %1", stays: "Laging bukas ang screen", title: "Patayin ang screen pagkalipas ng", never: "hindi kailanman", hint: "Tip: i-click dito para piliin kung kailan mamamatay ang screen.", seconds: "%1 s", minutes: "%1 min" },
  "fr": { after: "Écran éteint après %1", stays: "L'écran reste allumé", title: "Éteindre l'écran après", never: "jamais", hint: "Astuce : cliquez ici pour choisir quand l'écran s'éteint.", seconds: "%1 s", minutes: "%1 min" },
  "ga": { after: "Múchtar an scáileán tar éis %1", stays: "Fanann an scáileán ar siúl", title: "Múch an scáileán tar éis", never: "choíche", hint: "Leid: cliceáil anseo chun a roghnú cathain a mhúchtar an scáileán.", seconds: "%1 s", minutes: "%1 nóim" },
  "he": { after: "המסך כבה אחרי %1", stays: "המסך נשאר דולק", title: "כיבוי המסך אחרי", never: "אף פעם", hint: "טיפ: לחצו כאן כדי לבחור מתי המסך כבה.", seconds: "%1 שנ׳", minutes: "%1 דק׳" },
  "hi": { after: "%1 बाद स्क्रीन बंद", stays: "स्क्रीन चालू रहेगी", title: "स्क्रीन बंद होने का समय:", never: "कभी नहीं", hint: "सुझाव: स्क्रीन कब बंद हो, यह चुनने के लिए यहाँ क्लिक करें।", seconds: "%1 से.", minutes: "%1 मि." },
  "hr": { after: "Zaslon se gasi nakon %1", stays: "Zaslon ostaje uključen", title: "Ugasi zaslon nakon", never: "nikad", hint: "Savjet: kliknite ovdje da odaberete kada se zaslon gasi.", seconds: "%1 s", minutes: "%1 min" },
  "hu": { after: "A képernyő kikapcsol %1 után", stays: "A képernyő bekapcsolva marad", title: "Képernyő kikapcsolása:", never: "soha", hint: "Tipp: kattintson ide, és válassza ki, mikor kapcsoljon ki a képernyő.", seconds: "%1 mp", minutes: "%1 perc" },
  "id": { after: "Layar mati setelah %1", stays: "Layar tetap menyala", title: "Matikan layar setelah", never: "tidak pernah", hint: "Tips: klik di sini untuk memilih kapan layar mati.", seconds: "%1 dtk", minutes: "%1 mnt" },
  "is": { after: "Skjárinn slokknar eftir %1", stays: "Skjárinn helst kveiktur", title: "Slökkva á skjánum eftir", never: "aldrei", hint: "Ábending: smelltu hér til að velja hvenær skjárinn slokknar.", seconds: "%1 sek", minutes: "%1 mín" },
  "it": { after: "Schermo spento dopo %1", stays: "Lo schermo resta acceso", title: "Spegni lo schermo dopo", never: "mai", hint: "Suggerimento: fai clic qui per scegliere quando si spegne lo schermo.", seconds: "%1 s", minutes: "%1 min" },
  "ja": { after: "%1後に画面オフ", stays: "画面を常にオン", title: "画面オフまでの時間：", never: "しない", hint: "ヒント：ここをクリックすると、画面がオフになるまでの時間を選べます。", seconds: "%1秒", minutes: "%1分" },
  "ko": { after: "%1 후 화면 꺼짐", stays: "화면 항상 켜짐", title: "화면 꺼짐 시간:", never: "안 함", hint: "팁: 여기를 클릭해 화면이 꺼지는 시간을 선택하세요.", seconds: "%1초", minutes: "%1분" },
  "lt": { after: "Ekranas išsijungia po %1", stays: "Ekranas lieka įjungtas", title: "Išjungti ekraną po", never: "niekada", hint: "Patarimas: spustelėkite čia ir pasirinkite, kada išsijungs ekranas.", seconds: "%1 s", minutes: "%1 min" },
  "lv": { after: "Ekrāns izslēdzas pēc %1", stays: "Ekrāns paliek ieslēgts", title: "Izslēgt ekrānu pēc", never: "nekad", hint: "Padoms: noklikšķiniet šeit, lai izvēlētos, kad izslēgsies ekrāns.", seconds: "%1 s", minutes: "%1 min" },
  "ms": { after: "Skrin dimatikan selepas %1", stays: "Skrin sentiasa hidup", title: "Matikan skrin selepas", never: "tidak pernah", hint: "Petua: klik di sini untuk memilih bila skrin dimatikan.", seconds: "%1 saat", minutes: "%1 min" },
  "nl": { after: "Scherm uit na %1", stays: "Scherm blijft aan", title: "Scherm uitzetten na", never: "nooit", hint: "Tip: klik hier om te kiezen wanneer het scherm uitgaat.", seconds: "%1 s", minutes: "%1 min" },
  "no": { after: "Skjermen slås av etter %1", stays: "Skjermen forblir på", title: "Slå av skjermen etter", never: "aldri", hint: "Tips: klikk her for å velge når skjermen slås av.", seconds: "%1 s", minutes: "%1 min" },
  "pl": { after: "Ekran wyłącza się po %1", stays: "Ekran pozostaje włączony", title: "Wyłącz ekran po", never: "nigdy", hint: "Wskazówka: kliknij tutaj, aby wybrać, kiedy ekran ma się wyłączać.", seconds: "%1 s", minutes: "%1 min" },
  "pt": { after: "O ecrã desliga-se após %1", stays: "O ecrã fica sempre ligado", title: "Desligar o ecrã após", never: "nunca", hint: "Dica: clica aqui para escolheres quando o ecrã se desliga.", seconds: "%1 s", minutes: "%1 min" },
  "pt-BR": { after: "Tela apaga após %1", stays: "Tela sempre acesa", title: "Apagar a tela após", never: "nunca", hint: "Dica: clique aqui para escolher quando a tela apaga.", seconds: "%1 s", minutes: "%1 min" },
  "ro": { after: "Ecranul se stinge după %1", stays: "Ecranul rămâne aprins", title: "Stinge ecranul după", never: "niciodată", hint: "Sfat: fă clic aici pentru a alege când se stinge ecranul.", seconds: "%1 s", minutes: "%1 min" },
  "ru": { after: "Экран гаснет через %1", stays: "Экран не гаснет", title: "Выключать экран через", never: "никогда", hint: "Подсказка: нажмите здесь, чтобы выбрать, когда гаснет экран.", seconds: "%1 с", minutes: "%1 мин" },
  "si": { after: "%1 කට පසු තිරය නිවේ", stays: "තිරය දිගටම දැල්වේ", title: "තිරය නිවෙන වේලාව:", never: "කිසිදා නැත", hint: "ඉඟිය: තිරය නිවෙන්නේ කවදාදැයි තෝරා ගැනීමට මෙතැන ක්ලික් කරන්න.", seconds: "%1 තත්.", minutes: "%1 මිනි." },
  "sk": { after: "Obrazovka sa vypne po %1", stays: "Obrazovka zostane zapnutá", title: "Vypnúť obrazovku po", never: "nikdy", hint: "Tip: kliknutím sem vyberiete, kedy sa obrazovka vypne.", seconds: "%1 s", minutes: "%1 min" },
  "sl": { after: "Zaslon se izklopi po %1", stays: "Zaslon ostane vklopljen", title: "Izklopi zaslon po", never: "nikoli", hint: "Namig: kliknite tukaj in izberite, kdaj se zaslon izklopi.", seconds: "%1 s", minutes: "%1 min" },
  "sr": { after: "Екран се гаси након %1", stays: "Екран остаје укључен", title: "Угаси екран након", never: "никад", hint: "Савет: кликните овде да изаберете када се екран гаси.", seconds: "%1 с", minutes: "%1 мин" },
  "sv": { after: "Skärmen släcks efter %1", stays: "Skärmen förblir på", title: "Släck skärmen efter", never: "aldrig", hint: "Tips: klicka här för att välja när skärmen släcks.", seconds: "%1 s", minutes: "%1 min" },
  "sw": { after: "Skrini inazimika baada ya %1", stays: "Skrini inabaki ikiwaka", title: "Zima skrini baada ya", never: "kamwe", hint: "Kidokezo: bofya hapa kuchagua wakati skrini inazimika.", seconds: "%1 s", minutes: "%1 dak" },
  "ta": { after: "%1 பிறகு திரை அணையும்", stays: "திரை எப்போதும் இயக்கத்தில்", title: "திரை அணையும் நேரம்:", never: "ஒருபோதும் இல்லை", hint: "உதவிக்குறிப்பு: திரை எப்போது அணைய வேண்டும் என்பதைத் தேர்ந்தெடுக்க இங்கே கிளிக் செய்யவும்.", seconds: "%1 வி.", minutes: "%1 நிமி." },
  "th": { after: "ปิดหน้าจอหลัง %1", stays: "เปิดหน้าจอค้างไว้", title: "ปิดหน้าจอหลังจาก", never: "ไม่ปิด", hint: "เคล็ดลับ: คลิกที่นี่เพื่อเลือกว่าจะให้ปิดหน้าจอเมื่อใด", seconds: "%1 วิ", minutes: "%1 นาที" },
  "tr": { after: "Ekran %1 sonra kapanır", stays: "Ekran açık kalır", title: "Ekranın kapanma süresi:", never: "asla", hint: "İpucu: Ekranın ne zaman kapanacağını seçmek için buraya tıklayın.", seconds: "%1 sn", minutes: "%1 dk" },
  "uk": { after: "Екран гасне через %1", stays: "Екран не гасне", title: "Вимикати екран через", never: "ніколи", hint: "Порада: натисніть тут, щоб вибрати, коли гасне екран.", seconds: "%1 с", minutes: "%1 хв" },
  "ur": { after: "%1 بعد اسکرین بند", stays: "اسکرین آن رہے گی", title: "اسکرین بند ہونے کا وقت:", never: "کبھی نہیں", hint: "مشورہ: اسکرین کب بند ہو، یہ منتخب کرنے کے لیے یہاں کلک کریں۔", seconds: "%1 سیکنڈ", minutes: "%1 منٹ" },
  "uz": { after: "Ekran o‘chish vaqti: %1", stays: "Ekran doim yoniq", title: "Ekran o‘chish vaqti:", never: "hech qachon", hint: "Maslahat: ekran qachon o‘chishini tanlash uchun shu yerni bosing.", seconds: "%1 s", minutes: "%1 daq" },
  "vi": { after: "Tắt màn hình sau %1", stays: "Màn hình luôn bật", title: "Tắt màn hình sau", never: "không bao giờ", hint: "Mẹo: nhấp vào đây để chọn khi nào màn hình tắt.", seconds: "%1 giây", minutes: "%1 phút" },
  "zh-CN": { after: "%1后关闭屏幕", stays: "屏幕保持开启", title: "屏幕关闭时间：", never: "从不", hint: "提示：点击这里，选择屏幕何时关闭。", seconds: "%1 秒", minutes: "%1 分钟" },
  "zh-TW": { after: "%1後關閉螢幕", stays: "螢幕保持開啟", title: "螢幕關閉時間：", never: "永不", hint: "提示：點擊這裡，選擇螢幕何時關閉。", seconds: "%1 秒", minutes: "%1 分鐘" }
}

function table(language) {
  var code = String(language || "en")
  return strings[code] || strings[code.split("-")[0]] || strings.en
}

function text(language, key) {
  var value = table(language)[key]
  return value !== undefined ? value : strings.en[key]
}
