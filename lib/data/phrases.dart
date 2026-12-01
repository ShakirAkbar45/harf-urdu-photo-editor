/// Ready-to-use Urdu phrases. Poetry here is by Allama Iqbal and
/// Mirza Ghalib, whose works are in the public domain.
class PhraseGroup {
  const PhraseGroup(this.title, this.phrases);
  final String title;
  final List<String> phrases;
}

const List<PhraseGroup> phraseGroups = [
  PhraseGroup('Greetings', [
    'عید مبارک',
    'جمعہ مبارک',
    'رمضان مبارک',
    'سالگرہ مبارک',
    'شادی مبارک',
    'خوش آمدید',
  ]),
  PhraseGroup('Poetry', [
    'ستاروں سے آگے جہاں اور بھی ہیں',
    'خودی کو کر بلند اتنا',
    'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے',
    'دل ہی تو ہے نہ سنگ و خشت',
  ]),
  PhraseGroup('Everyday', [
    'شکریہ',
    'اللہ حافظ',
    'پاکستان زندہ باد',
    'امی جان',
    'میرا خواب',
  ]),
];

/// Templates shown on the home screen: text + background preset index.
class StarterTemplate {
  const StarterTemplate(this.title, this.text, this.gradientIndex);
  final String title;
  final String text;
  final int gradientIndex;
}

const List<StarterTemplate> starterTemplates = [
  StarterTemplate('Eid', 'عید مبارک', 0),
  StarterTemplate('Jumma', 'جمعہ مبارک', 3),
  StarterTemplate('Poetry', 'ستاروں سے آگے\nجہاں اور بھی ہیں', 1),
  StarterTemplate('Birthday', 'سالگرہ مبارک', 4),
  StarterTemplate('Welcome', 'خوش آمدید', 2),
];
