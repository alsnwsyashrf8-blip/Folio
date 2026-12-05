import 'package:flutter/widgets.dart';

const languageNames = {
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
  'es': 'Español',
  'tr': 'Türkçe',
  'ru': 'Русский',
  'zh': '中文',
  'ja': '日本語',
};

const _strings = <String, List<String>>{
  'people': ['الأشخاص', 'People', 'Personnes', 'Personas', 'Kişiler', 'Люди', '联系人', '人物'],
  'search': ['ابحث', 'Search', 'Rechercher', 'Buscar', 'Ara', 'Поиск', '搜索', '検索'],
  'empty': ['لا يوجد أحد بعد. أضف أول شخص.', 'No one yet. Add your first person.', 'Personne pour le moment. Ajoutez la première.', 'Aún no hay nadie. Añade la primera persona.', 'Henüz kimse yok. İlk kişiyi ekleyin.', 'Пока никого. Добавьте первого человека.', '还没有人。添加第一位吧。', 'まだ誰もいません。最初の人を追加してください。'],
  'add': ['إضافة شخص', 'Add person', 'Ajouter une personne', 'Añadir persona', 'Kişi ekle', 'Добавить человека', '添加人物', '人物を追加'],
  'edit': ['تعديل', 'Edit', 'Modifier', 'Editar', 'Düzenle', 'Изменить', '编辑', '編集'],
  'name': ['الاسم', 'Name', 'Nom', 'Nombre', 'Ad', 'Имя', '姓名', '名前'],
  'about': ['نبذة', 'About', 'À propos', 'Descripción', 'Hakkında', 'Описание', '简介', '概要'],
  'save': ['حفظ', 'Save', 'Enregistrer', 'Guardar', 'Kaydet', 'Сохранить', '保存', '保存'],
  'cancel': ['إلغاء', 'Cancel', 'Annuler', 'Cancelar', 'Vazgeç', 'Отмена', '取消', 'キャンセル'],
  'delete': ['حذف', 'Delete', 'Supprimer', 'Eliminar', 'Sil', 'Удалить', '删除', '削除'],
  'confirmDelete': ['سيُحذف نهائيا. هل أنت متأكد؟', 'This will be deleted permanently. Are you sure?', 'Suppression définitive. Confirmer ?', 'Se eliminará para siempre. ¿Seguro?', 'Kalıcı olarak silinecek. Emin misiniz?', 'Будет удалено навсегда. Вы уверены?', '将永久删除。确定吗？', '完全に削除されます。よろしいですか？'],
  'notebook': ['الكراس', 'Notebook', 'Carnet', 'Cuaderno', 'Defter', 'Тетрадь', '笔记本', 'ノート'],
  'files': ['المرفقات', 'Attachments', 'Pièces jointes', 'Adjuntos', 'Ekler', 'Вложения', '附件', '添付ファイル'],
  'write': ['اكتب هنا', 'Write here', 'Écrivez ici', 'Escribe aquí', 'Buraya yazın', 'Пишите здесь', '在此书写', 'ここに入力'],
  'newPage': ['صفحة جديدة', 'New page', 'Nouvelle page', 'Página nueva', 'Yeni sayfa', 'Новая страница', '新页面', '新しいページ'],
  'deletePage': ['حذف الصفحة', 'Delete page', 'Supprimer la page', 'Eliminar página', 'Sayfayı sil', 'Удалить страницу', '删除页面', 'ページを削除'],
  'print': ['طباعة', 'Print', 'Imprimer', 'Imprimir', 'Yazdır', 'Печать', '打印', '印刷'],
  'prev': ['السابقة', 'Previous', 'Précédente', 'Anterior', 'Önceki', 'Назад', '上一页', '前へ'],
  'next': ['التالية', 'Next', 'Suivante', 'Siguiente', 'Sonraki', 'Далее', '下一页', '次へ'],
  'gallery': ['صورة من المعرض', 'Photo from gallery', 'Image de la galerie', 'Foto de la galería', 'Galeriden fotoğraf', 'Фото из галереи', '从相册选择', 'ギャラリーから'],
  'camera': ['الكاميرا', 'Camera', 'Appareil photo', 'Cámara', 'Kamera', 'Камера', '相机', 'カメラ'],
  'file': ['ملف', 'File', 'Fichier', 'Archivo', 'Dosya', 'Файл', '文件', 'ファイル'],
  'pasteHint': ['الصق صورة من لوحة المفاتيح في مربع الكتابة', 'Paste an image from your keyboard into the text box', 'Collez une image depuis le clavier dans la zone de texte', 'Pega una imagen desde el teclado en el cuadro de texto', 'Klavyeden metin kutusuna görsel yapıştırın', 'Вставьте изображение с клавиатуры в поле текста', '从键盘将图片粘贴到文本框', 'キーボードから画像を入力欄に貼り付け'],
  'addImage': ['تأكيد إضافة الصورة', 'Confirm adding the image', 'Confirmer l\'ajout de l\'image', 'Confirmar la imagen', 'Görseli eklemeyi onayla', 'Подтвердить добавление', '确认添加图片', '画像の追加を確定'],
  'noFiles': ['لا توجد مرفقات', 'No attachments', 'Aucune pièce jointe', 'Sin adjuntos', 'Ek yok', 'Нет вложений', '没有附件', '添付はありません'],
  'failed': ['تعذر تنفيذ العملية', 'That did not work', 'L\'opération a échoué', 'No se pudo completar', 'İşlem başarısız', 'Не удалось выполнить', '操作失败', '操作に失敗しました'],
  'settings': ['الإعدادات', 'Settings', 'Réglages', 'Ajustes', 'Ayarlar', 'Настройки', '设置', '設定'],
  'language': ['اللغة', 'Language', 'Langue', 'Idioma', 'Dil', 'Язык', '语言', '言語'],
  'theme': ['المظهر', 'Appearance', 'Apparence', 'Apariencia', 'Görünüm', 'Оформление', '外观', '外観'],
  'system': ['حسب النظام', 'System', 'Système', 'Sistema', 'Sistem', 'Системное', '跟随系统', 'システム'],
  'light': ['فاتح', 'Light', 'Clair', 'Claro', 'Açık', 'Светлое', '浅色', 'ライト'],
  'dark': ['داكن', 'Dark', 'Sombre', 'Oscuro', 'Koyu', 'Тёмное', '深色', 'ダーク'],
  'aboutApp': ['حول التطبيق', 'About Folio', 'À propos de Folio', 'Acerca de Folio', 'Folio hakkında', 'О Folio', '关于 Folio', 'Folio について'],
  'tagline': ['كراس لكل شخص تعرفه', 'A notebook for everyone you know', 'Un carnet pour chaque proche', 'Un cuaderno para cada persona', 'Tanıdığın herkes için bir defter', 'Тетрадь для каждого знакомого', '为你认识的每个人准备一本笔记', '知り合い一人ひとりにノートを'],
};

const _codes = ['ar', 'en', 'fr', 'es', 'tr', 'ru', 'zh', 'ja'];

/// Looks a string up in the active language, falling back to English.
String tr(BuildContext context, String key) {
  final i = _codes.indexOf(Localizations.localeOf(context).languageCode);
  return _strings[key]?[i < 0 ? 1 : i] ?? key;
}
