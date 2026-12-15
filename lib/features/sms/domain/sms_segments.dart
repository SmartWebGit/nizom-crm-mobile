/// How many SMS a text takes, counted as the backend counts it (`SmsSegmentCalculator`): a text of
/// only GSM-7 characters fits 160 in one SMS (153 a part when split); any other letter (Cyrillic,
/// Tajik) makes it 70 (67 a part).
int smsSegments(String text) {
  if (text.isEmpty) return 0;
  final gsm = text.runes.every(_gsm7.contains);
  final single = gsm ? 160 : 70;
  final part = gsm ? 153 : 67;
  final length = text.runes.length;
  return length <= single ? 1 : (length + part - 1) ~/ part;
}

final Set<int> _gsm7 = {
  ...'@£\$¥èéùìòÇ\nØø\rÅåΔ_ΦΓΛΩΠΨΣΘΞÆæßÉ !"#¤%&\'()*+,-./0123456789:;<=>?¡'
          'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÑÜ§¿abcdefghijklmnopqrstuvwxyzäöñüà'
      .runes,
  ...'\f^{}\\[~]|€'.runes,
};
