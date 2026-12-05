#!/usr/bin/env python3
"""Translation table for UI strings. Writes Localizable.strings and ServicesMenu.strings to <output>/<language>.lproj/.

  scripts/make-strings.py build/LingoPerch.app/Contents/Resources

The source code looks up strings with L("…"), using the English string as the key. English uses the keys as they are.
To add a string, add one entry here (a missing key is shown in English).
"""
import os
import sys

LANGS = ["ja", "it", "es", "de", "fr", "pt-BR", "ru", "zh-Hans", "zh-Hant", "ko"]

# The name shown in the Services menu. The key is the same string as NSServices > NSMenuItem > default in Info.plist.
SERVICE = "Translate with LingoPerch"

# Key (English): [ja, it, es, de, fr, pt-BR, ru, zh-Hans, zh-Hant, ko]
T = {
    SERVICE: [
        "LingoPerch で翻訳", "Traduci con LingoPerch", "Traducir con LingoPerch", "Mit LingoPerch übersetzen",
        "Traduire avec LingoPerch", "Traduzir com o LingoPerch", "Перевести в LingoPerch",
        "用 LingoPerch 翻译", "用 LingoPerch 翻譯", "LingoPerch로 번역"],
    # Menu bar
    "Paste and Translate…": [
        "貼り付けて翻訳…", "Incolla e traduci…", "Pegar y traducir…", "Einsetzen und übersetzen …",
        "Coller et traduire…", "Colar e traduzir…", "Вставить и перевести…", "粘贴并翻译…", "貼上並翻譯⋯", "붙여넣고 번역…"],
    "Assign a Shortcut…": [
        "キーの割り当て…", "Assegna un'abbreviazione…", "Asignar un atajo…", "Kurzbefehl zuweisen …",
        "Attribuer un raccourci…", "Atribuir um atalho…", "Назначить сочетание клавиш…", "指定快捷键…", "指定快速鍵⋯", "단축키 지정…"],
    "Settings…": [
        "設定…", "Impostazioni…", "Ajustes…", "Einstellungen …", "Réglages…", "Ajustes…", "Настройки…", "设置…", "設定⋯", "설정…"],
    "Quit LingoPerch": [
        "LingoPerch を終了", "Esci da LingoPerch", "Salir de LingoPerch", "LingoPerch beenden", "Quitter LingoPerch",
        "Encerrar LingoPerch", "Завершить LingoPerch", "退出 LingoPerch", "結束 LingoPerch", "LingoPerch 종료"],
    "LingoPerch Settings": [
        "LingoPerch の設定", "Impostazioni di LingoPerch", "Ajustes de LingoPerch", "LingoPerch – Einstellungen",
        "Réglages de LingoPerch", "Ajustes do LingoPerch", "Настройки LingoPerch", "LingoPerch 设置", "LingoPerch 設定", "LingoPerch 설정"],
    "Paste and Translate": [
        "貼り付けて翻訳", "Incolla e traduci", "Pegar y traducir", "Einsetzen und übersetzen", "Coller et traduire",
        "Colar e traduzir", "Вставить и перевести", "粘贴并翻译", "貼上並翻譯", "붙여넣고 번역"],
    "No selected text was found.": [
        "選択されているテキストが見つかりませんでした。", "Nessun testo selezionato trovato.", "No se encontró texto seleccionado.",
        "Es wurde kein ausgewählter Text gefunden.", "Aucun texte sélectionné n'a été trouvé.", "Nenhum texto selecionado foi encontrado.",
        "Выделенный текст не найден.", "未找到所选文本。", "找不到所選文字。", "선택한 텍스트를 찾을 수 없습니다."],
    # Edit menu
    "Edit": ["編集", "Modifica", "Edición", "Bearbeiten", "Édition", "Editar", "Правка", "编辑", "編輯", "편집"],
    "Undo": ["取り消す", "Annulla", "Deshacer", "Widerrufen", "Annuler", "Desfazer", "Отменить", "撤销", "還原", "실행 취소"],
    "Redo": ["やり直す", "Ripristina", "Rehacer", "Wiederholen", "Rétablir", "Refazer", "Повторить", "重做", "重做", "실행 복귀"],
    "Cut": ["カット", "Taglia", "Cortar", "Ausschneiden", "Couper", "Cortar", "Вырезать", "剪切", "剪下", "오려두기"],
    "Copy": ["コピー", "Copia", "Copiar", "Kopieren", "Copier", "Copiar", "Скопировать", "拷贝", "拷貝", "복사하기"],
    "Paste": ["ペースト", "Incolla", "Pegar", "Einsetzen", "Coller", "Colar", "Вставить", "粘贴", "貼上", "붙여넣기"],
    "Select All": ["すべてを選択", "Seleziona tutto", "Seleccionar todo", "Alles auswählen", "Tout sélectionner",
                   "Selecionar Tudo", "Выбрать все", "全选", "全選", "전체 선택"],
    # Paste and Translate
    "Paste the text you want to translate.": [
        "訳したい文章を貼り付けてください。", "Incolla il testo che vuoi tradurre.", "Pega el texto que quieres traducir.",
        "Setze den Text ein, den du übersetzen möchtest.", "Collez le texte que vous souhaitez traduire.",
        "Cole o texto que você quer traduzir.", "Вставьте текст, который нужно перевести.", "请粘贴要翻译的文本。", "請貼上要翻譯的文字。", "번역할 텍스트를 붙여넣으세요."],
    "Click to paste and translate right away.": [
        "押すと、貼り付けてすぐ訳します。", "Fai clic per incollare e tradurre subito.", "Haz clic para pegar y traducir al instante.",
        "Klicken, um einzusetzen und sofort zu übersetzen.", "Cliquez pour coller et traduire aussitôt.",
        "Clique para colar e traduzir na hora.", "Нажмите, чтобы вставить и сразу перевести.", "点按即可粘贴并立即翻译。", "按一下即可貼上並立即翻譯。", "클릭하면 붙여넣고 바로 번역합니다."],
    "The translation appears here.": [
        "ここに訳が出ます。", "La traduzione appare qui.", "La traducción aparece aquí.", "Die Übersetzung erscheint hier.",
        "La traduction s'affiche ici.", "A tradução aparece aqui.", "Перевод появится здесь.", "译文将显示在这里。", "譯文會顯示在這裡。", "번역이 여기에 표시됩니다."],
    # Settings: shortcut
    "Shortcut": ["キーの割り当て", "Abbreviazione", "Atajo", "Kurzbefehl", "Raccourci", "Atalho", "Сочетание клавиш", "快捷键", "快速鍵", "단축키"],
    "Select text in another app and press your shortcut to see the translation. You assign the shortcut in the macOS Services settings.": [
        "ほかのアプリでテキストを選択してキーを押すと、訳が出ます。キーは macOS の「サービス」の設定で割り当てます。",
        "Seleziona del testo in un'altra app e premi la tua abbreviazione per vedere la traduzione. L'abbreviazione si assegna nelle impostazioni Servizi di macOS.",
        "Selecciona texto en otra app y pulsa tu atajo para ver la traducción. El atajo se asigna en los ajustes de Servicios de macOS.",
        "Wähle Text in einer anderen App aus und drücke deinen Kurzbefehl, um die Übersetzung zu sehen. Den Kurzbefehl weist du in den macOS-Einstellungen für Dienste zu.",
        "Sélectionnez du texte dans une autre app et appuyez sur votre raccourci pour voir la traduction. Le raccourci s'attribue dans les réglages Services de macOS.",
        "Selecione um texto em outro app e pressione seu atalho para ver a tradução. O atalho é atribuído nos ajustes de Serviços do macOS.",
        "Выделите текст в другом приложении и нажмите своё сочетание клавиш, чтобы увидеть перевод. Сочетание назначается в настройках служб macOS.",
        "在其他 App 中选中文本并按下你的快捷键，即可看到译文。快捷键在 macOS 的“服务”设置中指定。",
        "在其他 App 中選取文字並按下你的快速鍵，即可看到譯文。快速鍵在 macOS 的「服務」設定中指定。",
        "다른 앱에서 텍스트를 선택하고 단축키를 누르면 번역이 나타납니다. 단축키는 macOS의 서비스 설정에서 지정합니다."],
    "In the window that opens, expand “Text”, double-click the right edge of “%@”, then press the keys you want to use.": [
        "下のボタンで開く画面で「テキスト」を開き、「%@」の右端をダブルクリックして、使いたいキーを押してください。",
        "Nella finestra che si apre, espandi “Testo”, fai doppio clic sul bordo destro di “%@” e premi i tasti che vuoi usare.",
        "En la ventana que se abre, despliega “Texto”, haz doble clic en el borde derecho de “%@” y pulsa las teclas que quieras usar.",
        "Öffne im angezeigten Fenster „Text“, doppelklicke auf den rechten Rand von „%@“ und drücke die gewünschten Tasten.",
        "Dans la fenêtre qui s'ouvre, développez « Texte », double-cliquez sur le bord droit de « %@ », puis appuyez sur les touches souhaitées.",
        "Na janela que se abre, expanda “Texto”, clique duas vezes na borda direita de “%@” e pressione as teclas que quer usar.",
        "В открывшемся окне разверните «Текст», дважды нажмите на правый край строки «%@» и нажмите нужные клавиши.",
        "在打开的窗口中展开“文本”，连按“%@”一行的右侧，然后按下要使用的按键。",
        "在打開的視窗中展開「文字」，按兩下「%@」一列的右側，然後按下要使用的按鍵。",
        "열리는 윈도우에서 ‘텍스트’를 펼치고 ‘%@’의 오른쪽 끝을 이중 클릭한 다음, 사용할 키를 누르세요."],
    "We recommend %@ for this keyboard. If the frontmost app uses the same keys, that app's command runs instead, so choose a combination the apps you use don't.": [
        "このキーボードでのおすすめは %@ です。前面のアプリが同じキーを使っていると、そのアプリの機能が先に動くので、普段使うアプリと重ならない組み合わせにしてください。",
        "Per questa tastiera consigliamo %@. Se l'app in primo piano usa gli stessi tasti, viene eseguito il suo comando: scegli una combinazione che le app che usi non utilizzano.",
        "Para este teclado recomendamos %@. Si la app en primer plano usa las mismas teclas, se ejecuta su comando, así que elige una combinación que no usen tus apps.",
        "Für diese Tastatur empfehlen wir %@. Verwendet die vorderste App dieselben Tasten, wird stattdessen deren Befehl ausgeführt. Wähle daher eine Kombination, die deine Apps nicht verwenden.",
        "Pour ce clavier, nous recommandons %@. Si l'app au premier plan utilise les mêmes touches, c'est sa commande qui s'exécute : choisissez une combinaison que vos apps n'utilisent pas.",
        "Para este teclado, recomendamos %@. Se o app em primeiro plano usar as mesmas teclas, o comando dele será executado; escolha uma combinação que seus apps não usem.",
        "Для этой клавиатуры рекомендуем %@. Если активное приложение использует те же клавиши, сработает его команда, поэтому выберите сочетание, которое не используют ваши приложения.",
        "此键盘推荐使用 %@。如果前台 App 使用相同的按键，将执行该 App 的命令，因此请选择你常用的 App 未使用的组合。",
        "此鍵盤建議使用 %@。如果最前方的 App 使用相同的按鍵，會執行該 App 的指令，因此請選擇你常用的 App 未使用的組合。",
        "이 키보드에서는 %@를 추천합니다. 맨 앞의 앱이 같은 키를 사용하면 그 앱의 명령이 실행되므로, 자주 쓰는 앱과 겹치지 않는 조합을 선택하세요."],
    "If the frontmost app uses the same keys, that app's command runs instead, so choose a combination the apps you use don't.": [
        "前面のアプリが同じキーを使っていると、そのアプリの機能が先に動くので、普段使うアプリと重ならない組み合わせにしてください。",
        "Se l'app in primo piano usa gli stessi tasti, viene eseguito il suo comando: scegli una combinazione che le app che usi non utilizzano.",
        "Si la app en primer plano usa las mismas teclas, se ejecuta su comando, así que elige una combinación que no usen tus apps.",
        "Verwendet die vorderste App dieselben Tasten, wird stattdessen deren Befehl ausgeführt. Wähle daher eine Kombination, die deine Apps nicht verwenden.",
        "Si l'app au premier plan utilise les mêmes touches, c'est sa commande qui s'exécute : choisissez une combinaison que vos apps n'utilisent pas.",
        "Se o app em primeiro plano usar as mesmas teclas, o comando dele será executado; escolha uma combinação que seus apps não usem.",
        "Если активное приложение использует те же клавиши, сработает его команда, поэтому выберите сочетание, которое не используют ваши приложения.",
        "如果前台 App 使用相同的按键，将执行该 App 的命令，因此请选择你常用的 App 未使用的组合。",
        "如果最前方的 App 使用相同的按鍵，會執行該 App 的指令，因此請選擇你常用的 App 未使用的組合。",
        "맨 앞의 앱이 같은 키를 사용하면 그 앱의 명령이 실행되므로, 자주 쓰는 앱과 겹치지 않는 조합을 선택하세요."],
    "Current shortcut": ["いまのキー", "Abbreviazione attuale", "Atajo actual", "Aktueller Kurzbefehl", "Raccourci actuel",
                         "Atalho atual", "Текущее сочетание", "当前快捷键", "目前的快速鍵", "현재 단축키"],
    "Not assigned": ["未設定", "Non assegnata", "Sin asignar", "Nicht zugewiesen", "Non attribué", "Não atribuído", "Не назначено", "未指定", "未指定", "지정되지 않음"],
    "Assign a shortcut to start using LingoPerch.": [
        "LingoPerch を使い始めるには、キーを割り当ててください。", "Assegna un'abbreviazione per iniziare a usare LingoPerch.",
        "Asigna un atajo para empezar a usar LingoPerch.", "Weise einen Kurzbefehl zu, um LingoPerch zu verwenden.",
        "Attribuez un raccourci pour commencer à utiliser LingoPerch.", "Atribua um atalho para começar a usar o LingoPerch.",
        "Назначьте сочетание клавиш, чтобы начать пользоваться LingoPerch.", "请指定快捷键以开始使用 LingoPerch。", "請指定快速鍵以開始使用 LingoPerch。", "LingoPerch를 사용하려면 단축키를 지정하세요."],
    "Open Services Settings…": [
        "サービスの設定を開く…", "Apri impostazioni Servizi…", "Abrir ajustes de Servicios…", "Einstellungen für Dienste öffnen …",
        "Ouvrir les réglages Services…", "Abrir ajustes de Serviços…", "Открыть настройки служб…", "打开“服务”设置…", "打開「服務」設定⋯", "서비스 설정 열기…"],
    "Even without a shortcut, you can use the app menu > Services or right-click > Services. In apps that don't show Services, use “Paste and Translate…” from the menu bar icon.": [
        "キーを割り当てなくても、アプリ名のメニュー >「サービス」や、右クリック >「サービス」から呼べます。サービスが出ないアプリでは、メニューバーの「貼り付けて翻訳…」を使ってください。",
        "Anche senza abbreviazione puoi usare il menu dell'app > Servizi oppure clic destro > Servizi. Nelle app che non mostrano Servizi, usa “Incolla e traduci…” dall'icona nella barra dei menu.",
        "Aunque no asignes un atajo, puedes usar el menú de la app > Servicios o clic derecho > Servicios. En las apps que no muestran Servicios, usa “Pegar y traducir…” desde el icono de la barra de menús.",
        "Auch ohne Kurzbefehl kannst du das App-Menü > Dienste oder Rechtsklick > Dienste verwenden. In Apps ohne Dienste nutze „Einsetzen und übersetzen …“ über das Symbol in der Menüleiste.",
        "Même sans raccourci, vous pouvez utiliser le menu de l'app > Services ou un clic droit > Services. Dans les apps qui n'affichent pas Services, utilisez « Coller et traduire… » depuis l'icône de la barre des menus.",
        "Mesmo sem atalho, você pode usar o menu do app > Serviços ou clicar com o botão direito > Serviços. Em apps que não mostram Serviços, use “Colar e traduzir…” no ícone da barra de menus.",
        "Даже без сочетания клавиш можно использовать меню приложения > Службы или правый щелчок > Службы. В приложениях без служб используйте «Вставить и перевести…» в значке строки меню.",
        "即使不指定快捷键，也可以使用 App 菜单 >“服务”或右键 >“服务”。在不显示“服务”的 App 中，请使用菜单栏图标中的“粘贴并翻译…”。",
        "即使不指定快速鍵，也可以使用 App 選單 >「服務」或右鍵 >「服務」。在不顯示「服務」的 App 中，請使用選單列圖像中的「貼上並翻譯⋯」。",
        "단축키를 지정하지 않아도 앱 메뉴 > 서비스 또는 오른쪽 클릭 > 서비스로 사용할 수 있습니다. 서비스가 표시되지 않는 앱에서는 메뉴 막대 아이콘의 ‘붙여넣고 번역…’을 사용하세요."],
    # Settings: translation
    "Translation": ["翻訳", "Traduzione", "Traducción", "Übersetzung", "Traduction", "Tradução", "Перевод", "翻译", "翻譯", "번역"],
    "Translate into": ["翻訳先", "Traduci in", "Traducir a", "Übersetzen in", "Traduire en", "Traduzir para", "Переводить на", "翻译为", "翻譯為", "번역할 언어"],
    "When the text is already in that language": [
        "原文が翻訳先と同じ言語のとき", "Se il testo è già in quella lingua", "Si el texto ya está en ese idioma",
        "Wenn der Text bereits in dieser Sprache ist", "Si le texte est déjà dans cette langue", "Se o texto já estiver nesse idioma",
        "Если текст уже на этом языке", "原文已是该语言时", "原文已是該語言時", "원문이 이미 그 언어일 때"],
    "Launch at login": [
        "ログイン時に起動", "Apri al login", "Abrir al iniciar sesión", "Bei der Anmeldung öffnen", "Ouvrir à la connexion",
        "Abrir ao iniciar sessão", "Открывать при входе", "登录时打开", "登入時打開", "로그인 시 열기"],
    # Settings: language data
    "Fast (standard)": ["速さ優先（従来型）", "Veloce (standard)", "Rápido (estándar)", "Schnell (Standard)", "Rapide (standard)",
                        "Rápido (padrão)", "Быстрый (стандартный)", "速度优先（标准）", "速度優先（標準）", "빠르게(표준)"],
    "High quality (Apple Intelligence)": [
        "質優先（Apple Intelligence）", "Alta qualità (Apple Intelligence)", "Alta calidad (Apple Intelligence)",
        "Hohe Qualität (Apple Intelligence)", "Haute qualité (Apple Intelligence)", "Alta qualidade (Apple Intelligence)",
        "Высокое качество (Apple Intelligence)", "质量优先（Apple Intelligence）", "品質優先（Apple Intelligence）", "고품질(Apple Intelligence)"],
    "On-Device Translation": ["macOS ローカル翻訳", "Traduzione sul dispositivo", "Traducción en el dispositivo", "Übersetzung auf dem Gerät",
                              "Traduction sur l'appareil", "Tradução no dispositivo", "Перевод на устройстве", "设备端翻译", "裝置端翻譯", "기기 내 번역"],
    "Engine": ["エンジンの種類", "Motore", "Motor", "Engine", "Moteur", "Mecanismo", "Движок", "引擎", "引擎", "엔진"],
    "Language data  %@": ["言語データ  %@", "Dati lingua  %@", "Datos de idioma  %@", "Sprachdaten  %@", "Données de langue  %@",
                          "Dados de idioma  %@", "Языковые данные  %@", "语言数据  %@", "語言資料  %@", "언어 데이터  %@"],
    "Delete downloaded language data": [
        "ダウンロードした言語データの削除", "Elimina i dati lingua scaricati", "Eliminar los datos de idioma descargados",
        "Geladene Sprachdaten löschen", "Supprimer les données de langue téléchargées", "Apagar dados de idioma baixados",
        "Удалить загруженные языковые данные", "删除已下载的语言数据", "刪除已下載的語言資料", "다운로드한 언어 데이터 삭제"],
    "Open System Settings…": ["システム設定を開く…", "Apri Impostazioni di Sistema…", "Abrir Ajustes del Sistema…", "Systemeinstellungen öffnen …",
                              "Ouvrir Réglages Système…", "Abrir Ajustes do Sistema…", "Открыть Системные настройки…", "打开系统设置…", "打開系統設定⋯", "시스템 설정 열기…"],
    "On-device translation needs language data downloaded to your Mac. Click “Download…” and macOS asks for confirmation. Each engine has its own data. While the “Fast” data is missing, LingoPerch uses “High quality” if it is installed. Language data can only be deleted in macOS: System Settings > General > Language & Region > Translation Languages.": [
        "ローカル翻訳は、言語ごとのデータを端末にダウンロードしてから使います。「ダウンロード…」を押すと macOS の確認が出ます。データはエンジンの種類ごとに別です。「速さ優先」のデータが無いあいだは、入っていれば「質優先」で代わりに訳します。削除は macOS 側でしかできないので、システム設定 > 一般 > 言語と地域 > 翻訳言語 で行います。",
        "La traduzione sul dispositivo richiede dati lingua scaricati sul Mac. Fai clic su “Scarica…” e macOS chiede conferma. Ogni motore ha i propri dati. Finché mancano i dati “Veloce”, LingoPerch usa “Alta qualità” se è installato. I dati lingua si eliminano solo in macOS: Impostazioni di Sistema > Generali > Lingua e Zona > Lingue di traduzione.",
        "La traducción en el dispositivo necesita datos de idioma descargados en el Mac. Haz clic en “Descargar…” y macOS pedirá confirmación. Cada motor tiene sus propios datos. Mientras falten los datos de “Rápido”, LingoPerch usa “Alta calidad” si está instalado. Los datos de idioma solo se eliminan en macOS: Ajustes del Sistema > General > Idioma y región > Idiomas de traducción.",
        "Die Übersetzung auf dem Gerät benötigt Sprachdaten, die auf deinen Mac geladen werden. Klicke auf „Laden …“, dann fragt macOS nach einer Bestätigung. Jede Engine hat eigene Daten. Solange die Daten für „Schnell“ fehlen, verwendet LingoPerch „Hohe Qualität“, sofern installiert. Sprachdaten lassen sich nur in macOS löschen: Systemeinstellungen > Allgemein > Sprache & Region > Übersetzungssprachen.",
        "La traduction sur l'appareil nécessite des données de langue téléchargées sur votre Mac. Cliquez sur « Télécharger… » et macOS demande une confirmation. Chaque moteur a ses propres données. Tant que les données « Rapide » sont absentes, LingoPerch utilise « Haute qualité » s'il est installé. Les données de langue ne se suppriment que dans macOS : Réglages Système > Général > Langue et région > Langues de traduction.",
        "A tradução no dispositivo precisa de dados de idioma baixados no Mac. Clique em “Baixar…” e o macOS pede confirmação. Cada mecanismo tem seus próprios dados. Enquanto os dados de “Rápido” não existirem, o LingoPerch usa “Alta qualidade” se estiver instalado. Os dados de idioma só podem ser apagados no macOS: Ajustes do Sistema > Geral > Idioma e Região > Idiomas de Tradução.",
        "Для перевода на устройстве нужны языковые данные, загруженные на Mac. Нажмите «Загрузить…», и macOS запросит подтверждение. У каждого движка свои данные. Пока нет данных для «Быстрого», LingoPerch использует «Высокое качество», если оно установлено. Удалить языковые данные можно только в macOS: Системные настройки > Основные > Язык и регион > Языки перевода.",
        "设备端翻译需要先将语言数据下载到 Mac。点按“下载…”后，macOS 会要求确认。每种引擎有各自的数据。在缺少“速度优先”数据时，如果已安装“质量优先”，LingoPerch 会改用它。语言数据只能在 macOS 中删除：系统设置 > 通用 > 语言与地区 > 翻译语言。",
        "裝置端翻譯需要先將語言資料下載到 Mac。按一下「下載⋯」後，macOS 會要求確認。每種引擎有各自的資料。在缺少「速度優先」資料時，如果已安裝「品質優先」，LingoPerch 會改用它。語言資料只能在 macOS 中刪除：系統設定 > 一般 > 語言與地區 > 翻譯語言。",
        "기기 내 번역은 Mac에 언어 데이터를 다운로드한 뒤 사용합니다. ‘다운로드…’를 클릭하면 macOS가 확인을 요청합니다. 엔진마다 데이터가 따로 있습니다. ‘빠르게’ 데이터가 없는 동안에는 ‘고품질’이 설치되어 있으면 대신 사용합니다. 언어 데이터는 macOS에서만 삭제할 수 있습니다: 시스템 설정 > 일반 > 언어 및 지역 > 번역 언어."],
    "Download failed: %@": ["ダウンロードできませんでした: %@", "Download non riuscito: %@", "Error de descarga: %@", "Laden fehlgeschlagen: %@",
                            "Échec du téléchargement : %@", "Falha ao baixar: %@", "Не удалось загрузить: %@", "下载失败：%@", "下載失敗：%@", "다운로드 실패: %@"],
    "Downloaded": ["ダウンロード済み", "Scaricato", "Descargado", "Geladen", "Téléchargé", "Baixado", "Загружено", "已下载", "已下載", "다운로드됨"],
    "Download…": ["ダウンロード…", "Scarica…", "Descargar…", "Laden …", "Télécharger…", "Baixar…", "Загрузить…", "下载…", "下載⋯", "다운로드…"],
    "This language pair is not supported": [
        "この組み合わせには対応していません", "Questa coppia di lingue non è supportata", "Este par de idiomas no es compatible",
        "Dieses Sprachpaar wird nicht unterstützt", "Cette paire de langues n'est pas prise en charge", "Este par de idiomas não é compatível",
        "Эта языковая пара не поддерживается", "不支持此语言组合", "不支援此語言組合", "이 언어 조합은 지원되지 않습니다"],
    "Checking…": ["確認中…", "Verifica…", "Comprobando…", "Wird geprüft …", "Vérification…", "Verificando…", "Проверка…", "正在检查…", "正在檢查⋯", "확인 중…"],
    # Popup
    "The language data for on-device translation (%@) has not been downloaded yet.": [
        "macOS ローカル翻訳の言語データ（%@）が、まだダウンロードされていません。",
        "I dati lingua per la traduzione sul dispositivo (%@) non sono ancora stati scaricati.",
        "Los datos de idioma para la traducción en el dispositivo (%@) aún no se han descargado.",
        "Die Sprachdaten für die Übersetzung auf dem Gerät (%@) wurden noch nicht geladen.",
        "Les données de langue pour la traduction sur l'appareil (%@) n'ont pas encore été téléchargées.",
        "Os dados de idioma para tradução no dispositivo (%@) ainda não foram baixados.",
        "Языковые данные для перевода на устройстве (%@) ещё не загружены.",
        "设备端翻译的语言数据（%@）尚未下载。", "裝置端翻譯的語言資料（%@）尚未下載。", "기기 내 번역용 언어 데이터(%@)가 아직 다운로드되지 않았습니다."],
    "On-device translation does not support this pair (%1$@ → %2$@).": [
        "macOS ローカル翻訳は、この組み合わせ（%1$@ → %2$@）に対応していません。",
        "La traduzione sul dispositivo non supporta questa coppia (%1$@ → %2$@).",
        "La traducción en el dispositivo no admite este par (%1$@ → %2$@).",
        "Die Übersetzung auf dem Gerät unterstützt dieses Paar nicht (%1$@ → %2$@).",
        "La traduction sur l'appareil ne prend pas en charge cette paire (%1$@ → %2$@).",
        "A tradução no dispositivo não é compatível com este par (%1$@ → %2$@).",
        "Перевод на устройстве не поддерживает эту пару (%1$@ → %2$@).",
        "设备端翻译不支持此组合（%1$@ → %2$@）。", "裝置端翻譯不支援此組合（%1$@ → %2$@）。", "기기 내 번역은 이 조합(%1$@ → %2$@)을 지원하지 않습니다."],
    "Translation failed: %@": ["ローカル翻訳に失敗しました: %@", "Traduzione non riuscita: %@", "Error de traducción: %@", "Übersetzung fehlgeschlagen: %@",
                               "Échec de la traduction : %@", "Falha na tradução: %@", "Не удалось перевести: %@", "翻译失败：%@", "翻譯失敗：%@", "번역 실패: %@"],
    "Download fast engine…": ["高速版をダウンロード…", "Scarica il motore veloce…", "Descargar el motor rápido…", "Schnelle Engine laden …",
                              "Télécharger le moteur rapide…", "Baixar o mecanismo rápido…", "Загрузить быстрый движок…", "下载快速引擎…", "下載快速引擎⋯", "빠른 엔진 다운로드…"],
    "Copied": ["コピーしました", "Copiato", "Copiado", "Kopiert", "Copié", "Copiado", "Скопировано", "已拷贝", "已拷貝", "복사됨"],
    "Copy  ⌘C": ["コピー  ⌘C", "Copia  ⌘C", "Copiar  ⌘C", "Kopieren  ⌘C", "Copier  ⌘C", "Copiar  ⌘C", "Скопировать  ⌘C", "拷贝  ⌘C", "拷貝  ⌘C", "복사  ⌘C"],
    "Translating…": ["翻訳中…", "Traduzione in corso…", "Traduciendo…", "Wird übersetzt …", "Traduction en cours…", "Traduzindo…", "Перевод…", "正在翻译…", "正在翻譯⋯", "번역 중…"],
    "On-device translation": ["macOS ローカル翻訳", "Traduzione sul dispositivo", "Traducción en el dispositivo", "Übersetzung auf dem Gerät",
                              "Traduction sur l'appareil", "Tradução no dispositivo", "Перевод на устройстве", "设备端翻译", "裝置端翻譯", "기기 내 번역"],
    "On-device translation (high quality)": [
        "macOS ローカル翻訳（質優先）", "Traduzione sul dispositivo (alta qualità)", "Traducción en el dispositivo (alta calidad)",
        "Übersetzung auf dem Gerät (hohe Qualität)", "Traduction sur l'appareil (haute qualité)", "Tradução no dispositivo (alta qualidade)",
        "Перевод на устройстве (высокое качество)", "设备端翻译（质量优先）", "裝置端翻譯（品質優先）", "기기 내 번역(고품질)"],
}


def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def main(out):
    for key, values in T.items():
        assert len(values) == len(LANGS), key
    for i, lang in enumerate(["en"] + LANGS):
        d = os.path.join(out, f"{lang}.lproj")
        os.makedirs(d, exist_ok=True)
        text = lambda k: k if lang == "en" else T[k][i - 1]
        with open(os.path.join(d, "Localizable.strings"), "w", encoding="utf-8") as f:
            for k in T:
                f.write(f'"{esc(k)}" = "{esc(text(k))}";\n')
        with open(os.path.join(d, "ServicesMenu.strings"), "w", encoding="utf-8") as f:
            f.write(f'"{esc(SERVICE)}" = "{esc(text(SERVICE))}";\n')


if __name__ == "__main__":
    main(sys.argv[1])
