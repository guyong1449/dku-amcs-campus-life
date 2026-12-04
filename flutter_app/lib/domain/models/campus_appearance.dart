enum CampusSkinTone {
  light('Light skin', '浅肤色'),
  tan('Tan skin', '小麦肤色'),
  deep('Deep skin', '深肤色');

  const CampusSkinTone(this.english, this.chinese);
  final String english;
  final String chinese;
}

enum CampusCharacter {
  brunet(CampusSkinTone.light, 'Brown hair · brown eyes', '棕发 · 棕瞳'),
  blond(CampusSkinTone.light, 'Blond hair · blue eyes', '金发 · 蓝瞳'),
  tan(CampusSkinTone.tan, 'Black hair · brown eyes', '黑发 · 棕瞳'),
  bubblegum(CampusSkinTone.light, 'Pink hair · blue eyes', '粉发 · 蓝瞳'),
  black(CampusSkinTone.deep, 'Black hair · brown eyes', '黑发 · 棕瞳');

  const CampusCharacter(this.skinTone, this.english, this.chinese);
  final CampusSkinTone skinTone;
  final String english;
  final String chinese;

  String get assetPrefix => this == brunet ? '' : '$name/';
}

enum CampusHoodie {
  cocoa('Original outfit', '原装搭配'),
  americano('Americano', '美式咖啡'),
  blue('Blue', '蓝色'),
  darkPowder('Dark Powder', '深粉'),
  forest('Forest', '森林绿'),
  gorhibow('Gorhibow', '渐彩'),
  gothica('Gothica', '哥特黑'),
  gothiple('Gothiple', '哥特紫'),
  necco('Necco', '糖果色'),
  sand('Sand', '沙色'),
  sterillo('Sterillo', '素色'),
  yurio('Yurio', '尤里配色');

  const CampusHoodie(this.english, this.chinese);
  final String english;
  final String chinese;
  String get layer => 'hoodie_${name.toLowerCase()}';
}

enum CampusScarf {
  none('None', '不戴'),
  americana('Americana', '美式撞色'),
  black('Black', '黑色'),
  brown('Brown', '棕色'),
  buttermilk('Buttermilk', '奶油色'),
  caramel('Caramel', '焦糖色'),
  cobalt('Cobalt', '钴蓝'),
  darkBlue('Dark blue', '深蓝'),
  electricRainbow('Electric rainbow', '亮彩虹'),
  fuchsia('Fuchsia', '玫红'),
  green('Green', '绿色'),
  greenTea('Green tea', '抹茶绿'),
  indigo('Indigo', '靛蓝'),
  lavender('Lavender', '薰衣草紫'),
  offWhite('Off-white', '米白'),
  pastelRainbow('Pastel rainbow', '淡彩虹'),
  pink('Pink', '粉色'),
  pinkGora('Pink Gora', '撞色粉'),
  pumpkinSpice('Pumpkin spice', '南瓜橙'),
  purple('Purple', '紫色'),
  red('Red', '红色'),
  sunsetWine('Sunset wine', '暮色酒红'),
  sunSnow('Sun and snow', '日光雪色'),
  tieDye('Tie-dye', '扎染');

  const CampusScarf(this.english, this.chinese);
  final String english;
  final String chinese;
  String get layer => 'scarf_${name.toLowerCase()}';
}

class CampusAppearance {
  const CampusAppearance({
    this.character = CampusCharacter.brunet,
    this.hoodie = CampusHoodie.cocoa,
    this.scarf = CampusScarf.none,
  });

  final CampusCharacter character;
  final CampusHoodie hoodie;
  final CampusScarf scarf;

  factory CampusAppearance.fromJson(Object? value) {
    if (value is! Map) return const CampusAppearance();
    return CampusAppearance(
      character: CampusCharacter.values.asNameMap()[value['character']] ??
          CampusCharacter.brunet,
      hoodie: CampusHoodie.values.asNameMap()[value['hoodie']] ??
          CampusHoodie.cocoa,
      scarf: CampusScarf.values.asNameMap()[value['scarf']] ?? CampusScarf.none,
    );
  }

  Map<String, String> toJson() => {
        'character': character.name,
        'hoodie': hoodie.name,
        'scarf': scarf.name,
      };
}
