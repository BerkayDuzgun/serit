/// Projeyi çatallayanların değiştirmesi gereken adresler.
const repoUrl = 'https://github.com/BerkayDuzgun/serit';
const privacyUrl = '$repoUrl/blob/main/PRIVACY.md';

Uri reportUrl(String questionId, String version) => Uri.parse('$repoUrl/issues/new').replace(queryParameters: {
      'title': 'Soru hatası: $questionId',
      'labels': 'soru-hatası',
      'body': 'Soru: $questionId\nSürüm: $version\n\nHata nedir?\n\n\nDoğrusu ve kaynağı (varsa):\n',
    });
