import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/talk/talk.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/interface_options.dart';

Future<void> doActivityRecruit(Creature cr) async {
  activeSite = cr.site;

  RecruitData recruit = cr.activity.recruitData ?? recruitableCreatures.first;
  int difficulty = recruit.difficulty;
  String name = recruit.type.name;

  cr.train(Skill.streetSmarts, 5);

  erase();
  mvaddstrc(0, 0, white, "Adventures in Liberal Recruitment");
  printCreatureInfo(cr, showCarPrefs: ShowCarPrefs.onFoot);
  makeDelimiter();

  mvaddstrc(
    10,
    0,
    lightGray,
    "{name} asks around for a {type}...",
    params: {"name": cr.name, "type": LcsI18n.tr(name)},
  );

  await getKey();

  int recruitCount = 0;
  encounter.clear();

  if (difficulty < 10) {
    // Generate recruitment candidates
    recruitCount = (cr.skillRoll(Skill.streetSmarts, take10: true) / difficulty)
        .round();
    if (recruitCount > 10) recruitCount = 10;
    for (int i = 0; i < recruitCount; i++) {
      encounter.add(Creature.fromId(recruit.type.id));
    }
  }

  if (recruitCount < 1) {
    _printRecruitFailure(cr, name);
    await getKey();
    return;
  } else if (recruitCount == 1) {
    printRecruitMeetingConfirmation(cr, encounter[0]);
    await getKey();

    erase();
    mvaddstrc(0, 0, white, "Adventures in Liberal Recruitment");
    printCreatureInfo(encounter[0], showCarPrefs: ShowCarPrefs.onFoot);
    makeDelimiter();
    await talk(cr, encounter[0]);
  } else {
    while (true) {
      erase();
      mvaddstrc(0, 0, white, "Adventures in Liberal Recruitment");
      printCreatureInfo(cr, showCarPrefs: ShowCarPrefs.onFoot);
      makeDelimiter();

      mvaddstrc(
        10,
        0,
        lightGray,
        "{name} was able to get information on multiple people.",
        params: {"name": cr.name},
      );
      for (int i = 0; i < recruitCount; i++) {
        String letter = letterAPlus(i);
        addOptionText(
          12 + i,
          0,
          letter,
          "{letter} - &{color}{name} {ageGender}",
          params: {
            "letter": letter,
            "color": ColorKey.fromColor(encounter[i].align.color),
            "name": localizedCreatureName(encounter[i]),
            "ageGender": creatureAgeAndGender(encounter[i]),
          },
          noTranslate: true,
        );
      }
      addOptionText(
        12 + recruitCount + 1,
        0,
        "Enter/Escape",
        "Enter/Escape - Call it a day",
      );

      int c = await getKey();

      if (isBackKey(c)) break;
      c -= 'a'.codePoint;
      if (c >= 0 && c < encounter.length) {
        siteAlarm = false;
        siteAlienated = SiteAlienation.none;

        Creature target = encounter[c];
        erase();
        mvaddstrc(0, 0, white, "Adventures in Liberal Recruitment");
        printCreatureInfo(target, showCarPrefs: ShowCarPrefs.onFoot);
        makeDelimiter();

        await talk(cr, target);
        encounter.remove(target);
        recruitCount--;
        if (recruitCount <= 0) break;
      }
    }
    encounter.clear();
  }
}

@visibleForTesting
void printRecruitMeetingConfirmation(Creature recruiter, Creature recruit) {
  final prefix = LcsI18n.processString(
    "{name} managed to set up a meeting with ",
    {"name": recruiter.name},
  );
  final candidate = LcsI18n.processString("{name} {ageGender}", {
    "name": localizedCreatureName(recruit),
    "ageGender": creatureAgeAndGender(recruit),
  });
  final suffix = LcsI18n.tr(".");
  setColor(lightGray);
  addparagraph(
    11,
    0,
    "{prefix}&{candidateColor}{candidate}&w{suffix}",
    x2: console.width,
    params: {
      "prefix": prefix,
      "candidateColor": recruit.align.colorKey,
      "candidate": candidate,
      "suffix": suffix,
    },
    noTranslate: true,
  );
}

void _printRecruitFailure(Creature cr, String recruitTypeName) {
  const template = "{name} was unable to track down a {type}.";
  final typeLabel = LcsI18n.tr(recruitTypeName);
  final fixedPortion = LcsI18n.processString(template, {
    "name": "",
    "type": typeLabel,
  });
  var nameWidth = console.width - strLenX(fixedPortion);
  if (nameWidth < 1) nameWidth = 1;

  mvaddstrcFitted(
    11,
    0,
    lightGray,
    template,
    console.width,
    params: {"name": fitConsoleText(cr.name, nameWidth), "type": typeLabel},
  );
}

class RecruitData {
  RecruitData(this.type, this.name, this.difficulty);
  final String name;
  final CreatureType type;
  int difficulty;
}

List<RecruitData>? _recruitData;
List<RecruitData> get recruitableCreatures {
  List<RecruitData>? recruitData = _recruitData;
  if (recruitData == null) {
    recruitData = creatureTypes.values
        .map<RecruitData?>((e) {
          int? difficulty = e.recruitActivityDifficulty;
          if (difficulty == null) return null;
          return RecruitData(e, e.name, difficulty);
        })
        .nonNulls
        .toList();
    _recruitData = recruitData;
  }
  for (int i = 0; i < recruitData.length; i++) {
    // Dynamic difficulty for certain creatures
    if (recruitData[i].type.id == CreatureTypeIds.mutant) {
      if (mutantsCommon) {
        recruitData[i].difficulty = 2;
      } else if (mutantsPossible) {
        recruitData[i].difficulty = 6;
      } else {
        recruitData.removeAt(i--);
      }
    }
  }
  recruitData.sort(
    (a, b) => (a.difficulty - b.difficulty) * 2 + a.name.compareTo(b.name),
  );
  return recruitData;
}
