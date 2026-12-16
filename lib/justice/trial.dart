/* monthly - hold trial on a liberal */
import 'dart:math';

import 'package:lcs_new_age/basemode/blind_time_log.dart';

import 'package:lcs_new_age/common_actions/common_actions.dart';

import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';

import 'package:lcs_new_age/engine/engine.dart';

import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';

import 'package:lcs_new_age/i18n/i18n.dart';

import 'package:lcs_new_age/items/clothing.dart';

import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/prison.dart';

import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';

import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

/* monthly - hold trial on a liberal */
enum TrialOutcome { retrial, acquittal, guilty, lenience }

Future<void> trial(Creature g) async {
  TrialOutcome trialOutcome;

  // If their old base is no longer under LCS control, wander back to the
  // homeless camp instead.
  if (g.base?.controller != SiteController.lcs) {
    g.base = findSiteInSameCity(g.base?.city, SiteType.homelessEncampment);
  }
  g.location = g.base;

  erase();
  mvaddstrc(1, 1, white, "{name} is standing trial.", params: {"name": g.name});
  await getKey();

  setColor(lightGray);
  int weakEvidencePenalty = 0;

  if (!g.isCriminal) {
    // Some token nothing charge
    Crime crime = [
      Crime.resistingArrest,
      Crime.loitering,
      Crime.disturbingThePeace,
    ].random;
    criminalize(g, crime);
    weakEvidencePenalty = 60;
  }

  int scarefactor = 0;
  // *JDS* Scarefactor is the severity of the case against you; if you're a really
  // nasty person with a wide variety of major charges against you, then scarefactor
  // can get up there

  for (var c in g.wantedForCrimes.entries.where((e) => e.value > 0)) {
    scarefactor += sqrt(crimeHeat(c.key) * c.value).round();
  }

  //CHECK FOR SLEEPERS
  Creature? sleeperjudge;
  Creature? sleeperlawyer;
  int maxsleeperskill = 0;
  for (Creature p in pool.where(
    (p) => p.alive && p.sleeperAgent && p.location?.city == g.location?.city,
  )) {
    if (p.type.id == CreatureTypeIds.conservativeJudge ||
        p.type.id == CreatureTypeIds.liberalJudge) {
      if (p.infiltration * 100 >= lcsRandom(100)) sleeperjudge = p;
    }
    if (p.type.id == CreatureTypeIds.lawyer) {
      if (p.skill(Skill.law) + p.skill(Skill.persuasion) >= maxsleeperskill) {
        sleeperlawyer = p;
        maxsleeperskill = p.skill(Skill.law) + p.skill(Skill.persuasion);
      }
    }
  }

  //STATE CHARGES
  setColor(lightGray);
  move(3, 1);
  if (sleeperjudge != null) {
    addstr(
      "Sleeper {judge} reads the charges, trying to hide a smile:",
      params: {"judge": sleeperjudge.name},
    );
    g.confessions = 0; // Sleeper judge prevents these lunatics from testifying
  } else {
    addstr("The judge reads the charges:");
  }

  final chargeItems = <String>[];

  String formatChargeList() {
    if (chargeItems.length == 1) return chargeItems.single;
    if (chargeItems.length == 2) {
      return LcsI18n.processString("{first} and {second}", {
        "first": chargeItems.first,
        "second": chargeItems.last,
      });
    }
    String leadingItems = chargeItems.first;
    for (final item in chargeItems.skip(1).take(chargeItems.length - 2)) {
      leadingItems = LcsI18n.processString("{items}, {item}", {
        "items": leadingItems,
        "item": item,
      });
    }
    return LcsI18n.processString("{items}, and {last}", {
      "items": leadingItems,
      "last": chargeItems.last,
    });
  }

  Future<void> listCrime(Crime crime) async {
    final count = g.wantedForCrimes[crime]!;
    final translatedCrime = LcsI18n.tr(crime.chargedWith);
    chargeItems.add(
      count > 1
          ? LcsI18n.processString("{count} counts of {crime}", {
              "count": count,
              "crime": translatedCrime,
            })
          : translatedCrime,
    );
    final charges = LcsI18n.processString(
      "The defendant, {name}, is charged with {charges}.",
      {"name": g.properName, "charges": formatChargeList()},
    );
    setColor(red);
    addparagraph(5, 1, charges, noTranslate: true);
    await getKey();
  }

  for (var c in g.wantedForCrimes.entries.where((e) => e.value > 0)) {
    await listCrime(c.key);
  }

  int y = console.y - 1;

  if (g.confessions > 0) {
    move(y += 2, 1);
    if (g.confessions > 1) {
      if (sleeperjudge != null) {
        addstr(
          "The judge has blocked {count} ex-LCS members from testifying against {name}.",
          params: {"count": g.confessions.toString(), "name": g.name},
        );
        g.confessions = 0;
      } else {
        addstr(
          "{count} former LCS members will testify against {name}.",
          params: {"count": g.confessions.toString(), "name": g.name},
        );
      }
    } else {
      if (sleeperjudge != null) {
        addstr(
          "The judge has blocked an ex-LCS member from testifying against {name}.",
          params: {"name": g.name},
        );
        g.confessions = 0;
      } else {
        addstr(
          "A former LCS member will testify against {name}.",
          params: {"name": g.name},
        );
      }
    }

    await getKey();
  }

  //CHOOSE DEFENSE
  mvaddstrc(y + 2, 1, lightGray, "How will you conduct the defense?");

  y += 4;
  addOptionText(y++, 1, "A", "A - Use a court-appointed attorney.");
  addOptionText(y++, 1, "B", "B - Defend self!");
  addOptionText(y++, 1, "C", "C - Plead guilty.");
  addOptionText(
    y++,
    1,
    "D",
    "D - Pay \$5000 to hire Elite Liberal Attorney {attorney}",
    params: {"attorney": uniqueCreatures.aceLiberalAttorney.name},
    enabledWhen: ledger.funds >= 5000,
  );
  if (sleeperlawyer != null) {
    addOptionText(
      y++,
      1,
      "E",
      "E - Accept sleeper {lawyer}'s offer to assist pro bono",
      params: {"lawyer": sleeperlawyer.name},
    );
  }
  mvaddstrc(++y, 5, lightGray, "Your relevant skills if you defend yourself: ");
  mvaddstr(
    ++y,
    5,
    "Law: {law}",
    params: {"law": g.skill(Skill.law).toString()},
  );
  mvaddstr(
    y,
    25,
    "Persuasion: {persuasion}",
    params: {"persuasion": g.skill(Skill.persuasion).toString()},
  );
  if (sleeperlawyer != null) {
    mvaddstr(
      ++y,
      5,
      "{name}'s relevant skills: ",
      params: {"name": sleeperlawyer.name},
    );
    mvaddstr(
      ++y,
      5,
      "Law: {law}",
      params: {"law": sleeperlawyer.skill(Skill.law).toString()},
    );
    mvaddstr(
      y,
      25,
      "Persuasion: {persuasion}",
      params: {"persuasion": sleeperlawyer.skill(Skill.persuasion).toString()},
    );
  }

  int defense;
  int c;
  String? attorneyname;
  while (true) {
    c = await getKey();
    if (c == Key.a) {
      defense = 0;
      break;
    }
    if (c == Key.b) {
      defense = 1;
      break;
    }
    if (c == Key.c) {
      defense = 2;
      break;
    }
    if (c == Key.d && ledger.funds >= 5000) {
      ledger.subtractFunds(5000, Expense.legalFees);
      defense = 3;
      attorneyname = uniqueCreatures.aceLiberalAttorney.name;
      break;
    }
    if (c == Key.e && sleeperlawyer != null) {
      defense = 4;
      attorneyname = sleeperlawyer.name;
      break;
    }
  }

  //TRIAL
  if (defense != 2) {
    int prosecution = 0;
    erase();

    mvaddstrc(
      1,
      1,
      white,
      "{name} is standing trial.",
      params: {"name": g.name},
    );

    //TRIAL MESSAGE
    mvaddstrc(3, 1, lightGray, "The trial proceeds.  Jury selection is first.");

    await getKey();

    //JURY MAKEUP MESSAGE
    setColor(lightGray);
    void showJuryMakeup(String text, {Map<String, dynamic>? params}) {
      addparagraph(5, 1, text, params: params);
    }

    int jury =
        lcsRandom(61) -
        (60 * politics.publicMood()) ~/
            100; // Political leanings of the population determine your jury
    if (sleeperjudge != null) jury -= 20;
    if (defense == 3) // Hired $5000 ace attorney
    {
      if (!oneIn(10)) {
        showJuryMakeup(
          "{attorney} ensures the jury is stacked in {name}'s favor!",
          params: {"attorney": attorneyname, "name": g.name},
        );

        if (jury > 0) jury = 0;
        jury -= 30;
      } else {
        setColor(red);
        showJuryMakeup(
          "{attorney}'s CONSERVATIVE ARCH-NEMESIS will represent the prosecution!!!",
          params: {"attorney": attorneyname},
        );

        jury = 0;
        prosecution += 100; // DUN DUN DUN!!
      }
    } else if (jury <= -29) {
      setColor(lightGreen);
      switch (lcsRandom(4)) {
        case 0:
          showJuryMakeup(
            "{gname}'s best friend from childhood on the jury.",
            params: {"gname": g.name},
          );
        case 1:
          showJuryMakeup("The jury is Flaming Liberal.");
        case 2:
          showJuryMakeup("A few of the jurors are closet Socialists.");
        case 3:
          showJuryMakeup(
            "One of the jurors flashes a SECRET LIBERAL HAND SIGNAL when no one is looking.",
          );
      }
    } else if (jury <= -15) {
      showJuryMakeup("The jury is fairly Liberal.");
    } else if (jury < 15) {
      showJuryMakeup("The jury is quite moderate.");
    } else if (jury < 29) {
      showJuryMakeup("The jury is a bit Conservative.");
    } else {
      setColor(yellow);
      switch (lcsRandom(4)) {
        case 0:
          showJuryMakeup(
            "Such a collection of Conservative jurors has never before been assembled.",
          );
        case 1:
          showJuryMakeup(
            "One of the accepted jurors is a Conservative activist.",
          );
        case 2:
          showJuryMakeup("A few of the jurors are members of the KKK.");
        case 3:
          showJuryMakeup("The jury is frighteningly Conservative.");
      }
    }

    await getKey();

    //PROSECUTION MESSAGE
    // *JDS* The bigger your record, the stronger the evidence
    prosecution +=
        40 +
        lcsRandom(101) +
        scarefactor +
        (20 * g.confessions) -
        weakEvidencePenalty;
    if (sleeperjudge != null) prosecution >>= 1;
    if (defense == 3) prosecution -= 60;

    setColor(lightGray);
    move(7, 1);

    if (prosecution <= 0) {
      addstr(
        "The police seem to have confused {name} with someone else.",
        params: {"name": g.name},
      );
    } else if (prosecution <= 25) {
      addstr(
        "The accusations against {name} are largely baseless.",
        params: {"name": g.name},
      );
    } else if (prosecution <= 50) {
      addstr("The prosecution's case seems pretty fragile.");
    } else if (prosecution <= 75) {
      addstr("The prosecution gives a standard presentation.");
    } else if (prosecution <= 125) {
      addstr("The prosecution's case is solid.");
    } else if (prosecution <= 175) {
      addstr("The prosecution makes an airtight case.");
    } else {
      addstr("The volume of evidence is overwhelming and incredibly damning.");
    }

    await getKey();

    jury += lcsRandom(prosecution ~/ 2 + 1) + prosecution ~/ 2;

    //DEFENSE MESSAGE
    setColor(lightGray);
    move(9, 1);

    int defensepower = 0;
    if (defense == 0 || defense == 3 || defense == 4) {
      if (defense == 0) {
        // Court-appointed attorney
        Creature attorney = Creature.fromId(CreatureTypeIds.lawyer);
        defensepower =
            lcsRandom(71) +
            attorney.skill(Skill.law) * 2 +
            attorney.skill(Skill.persuasion) * 2;
      } else if (defense == 3) {
        // Ace Liberal attorney
        defensepower = lcsRandom(71) + 80;
      } else if (defense == 4) {
        // Sleeper attorney
        defensepower =
            lcsRandom(71) +
            sleeperlawyer!.skill(Skill.law) * 4 +
            sleeperlawyer.skill(Skill.persuasion) * 4;
        sleeperlawyer.train(Skill.law, prosecution);
        sleeperlawyer.train(Skill.persuasion, prosecution);
      }

      if (defensepower <= 15) {
        addstr("The defense attorney rarely showed up.");
      } else if (defensepower <= 25) {
        addstr("The defense is pathetic.");
      } else if (defensepower <= 50) {
        addstr("The defense is lackluster.");
      } else if (defensepower <= 75) {
        addstr("Defense arguments are pretty good.");
      } else if (defensepower <= 100) {
        addstr("The defense is really slick.");
      } else if (defensepower <= 145) {
        if (prosecution < 100) {
          addstr("The defense makes the prosecution look like amateurs.");
        } else {
          addstr("The defense is extremely compelling.");
        }
      } else {
        if (prosecution < 100) {
          addstr(
            "{attorney}'s arguments make several of the jurors stand up ",
            params: {"attorney": attorneyname},
          );
          mvaddstr(
            10,
            1,
            "and shout \"NOT GUILTY!\" before deliberations even began.",
          );
          if (defense == 4) addjuice(sleeperlawyer!, 50, 1000); // Bow please
        } else {
          addstr(
            "{attorney}! conducts an incredible defense.",
            params: {"attorney": attorneyname},
          );
        }
      }
    }
    if (defense == 1) {
      // Self-defense; generally worse than a lawyer, but if you're a rockstar
      // maybe you can pull it off
      defensepower =
          (g.skill(Skill.persuasion)) * 4 +
          (g.skill(Skill.law)) * 4 +
          lcsRandom(51);

      // Persuasion alone won't save you if you legally bungled it
      if (g.skill(Skill.law) < 2) defensepower -= 40;

      g.train(Skill.persuasion, prosecution);
      g.train(Skill.law, prosecution);

      String verdict = switch (defensepower) {
        _ when defensepower <= 0 => "{name} just looks {pronoun} guilty.",
        _ when defensepower <= 25 => "{name}'s case really sucks.",
        _ when defensepower <= 50 =>
          "{name} does all right, but makes some mistakes.",
        _ when defensepower <= 75 => "{name}'s arguments are pretty good.",
        _ when defensepower <= 100 => "{name} works the jury very well.",
        _ when defensepower <= 150 => "{name} makes a very powerful case.",
        _ => "{name} has the jury, judge, and prosecution crying for freedom.",
      };
      mvaddstr(
        10,
        1,
        LcsI18n.processStringGendered(verdict, {
          "name": g.name,
          "pronoun": g.gender.himselfHerself,
        }, gender: g.gender),
        noTranslate: true,
      );
      if (defensepower > 150) {
        addjuice(g, 50, 1000); // That shit is legend
      }
    }
    await getKey();
    mvaddstrc(12, 1, lightGray, "The jury leaves to consider the case.");
    await getKey();
    erase();
    mvaddstrc(1, 1, lightGray, "The jury has returned from deliberations.");
    await getKey();

    //HUNG JURY
    if (defensepower == jury) {
      mvaddstrc(3, 1, yellow, "But they can't reach a verdict!");
      await getKey();

      //RE-TRY
      if (oneIn(2) || scarefactor >= 10 || g.confessions > 0) {
        mvaddstrc(5, 1, lightGray, "The case will be re-tried next month.");
        trialOutcome = TrialOutcome.retrial;

        await getKey();

        g.location = findSiteInSameCity(g.site?.city, SiteType.courthouse);
      }
      //NO RE-TRY
      else {
        mvaddstrc(
          5,
          1,
          lightGray,
          "The prosecution declines to re-try the case.",
        );
        trialOutcome = TrialOutcome.acquittal;

        await getKey();
      }
    }
    //ACQUITTAL!
    else if (defensepower > jury) {
      mvaddstrc(3, 1, lightGreen, "NOT GUILTY!");
      await getKey();

      trialOutcome = TrialOutcome.acquittal;

      // Juice sleeper
      if (defense == 4) addjuice(sleeperlawyer!, 25, 1000);
      // Juice for self-defense
      if (defense == 1) addjuice(g, 25, 1000);
    }
    //LENIENCE
    else //Guilty
    {
      // Juice for getting convicted of something :)
      addjuice(g, 25, 1000);

      // Check for lenience; sleeper judge will always be merciful
      if (defensepower / 3 >= jury / 4 || sleeperjudge != null) {
        trialOutcome = TrialOutcome.lenience;
      } else {
        trialOutcome = TrialOutcome.guilty;
      }
    }
  }
  //GUILTY PLEA
  else {
    erase();
    mvaddstrc(1, 1, lightGray, "The court accepts the plea.");

    await getKey();

    // Check for lenience; sleeper judge will always be merciful
    if (sleeperjudge != null || oneIn(2)) {
      trialOutcome = TrialOutcome.lenience;
    } else {
      trialOutcome = TrialOutcome.guilty;
    }
  }

  if (trialOutcome == TrialOutcome.guilty ||
      trialOutcome == TrialOutcome.lenience) {
    await penalize(g, trialOutcome == TrialOutcome.lenience);
  }

  if (trialOutcome == TrialOutcome.acquittal) {
    if (g.sentence == 0) {
      mvaddstrc(5, 1, lightGreen, "{name} is free!", params: {"name": g.name});
    } else {
      mvaddstrc(
        5,
        1,
        lightGray,
        "{name} will be returned to prison to resume {pronoun} earlier sentence.",
        params: {
          "name": g.name,
          "pronoun": LcsI18n.translatePronoun(
            g.gender.hisHer,
            role: PronounRole.possessive,
          ),
        },
      );
      g.sentence--;
      if (g.deathPenalty) {
        g.sentence = 3;
        mvaddstr(
          7,
          1,
          "The execution is scheduled to occur three months from now.",
        );
      }
    }
    await getKey();
  }

  //CLEAN UP LAW FLAGS
  for (var c in g.wantedForCrimes.entries) {
    g.wantedForCrimes[c.key] = 0;
  }
  //Clean up heat, confessions
  g.heat = 0;
  g.confessions = 0;
  //PLACE PRISONER
  if (g.sentence != 0) {
    imprison(g);
  } else {
    Clothing clothes = Clothing("CLOTHING_CLOTHES");
    g.giveArmor(clothes, null);
  }
  switch (trialOutcome) {
    case TrialOutcome.retrial:
      final text = LcsI18n.processString(
        "{name}'s trial was hung and will be re-tried.",
        {"name": g.name},
      );
      if (!canSeeThings) logBlindEvent(text);
    case TrialOutcome.acquittal:
      if (g.sentence == 0) {
        logBlindEvent(
          LcsI18n.processString("{name} was acquitted and set free.", {
            "name": g.name,
          }),
        );
      } else {
        logBlindEvent(
          LcsI18n.processString(
            "{name} was acquitted but returns to prison to serve time.",
            {"name": g.name},
          ),
        );
      }
    case TrialOutcome.guilty:
    case TrialOutcome.lenience:
      if (g.deathPenalty) {
        logBlindEvent(
          LcsI18n.processString("{name} was sentenced to death.", {
            "name": g.name,
          }),
        );
      } else if (g.sentence < 0) {
        logBlindEvent(
          LcsI18n.processString("{name} was sentenced to life in prison.", {
            "name": g.name,
          }),
        );
      } else if (g.sentence == 0) {
        logBlindEvent(
          LcsI18n.processString(
            "{name} was sentenced to time served and set free.",
            {"name": g.name},
          ),
        );
      } else if (g.sentence >= 36) {
        logBlindEvent(
          LcsI18n.processString(
            "{name} was sentenced to {years} years in prison.",
            {"name": g.name, "years": g.sentence ~/ 12},
          ),
        );
      } else {
        if (g.sentence == 1) {
          logBlindEvent(
            LcsI18n.processString(
              "{name} was sentenced to {months} month in prison.",
              {"name": g.name, "months": g.sentence},
            ),
          );
        } else {
          logBlindEvent(
            LcsI18n.processString(
              "{name} was sentenced to {months} months in prison.",
              {"name": g.name, "months": g.sentence},
            ),
          );
        }
      }
  }
}

/* monthly - sentence a liberal */
Future<void> penalize(Creature g, bool lenient) async {
  mvaddstrc(3, 1, red, "GUILTY!");

  await getKey();

  int oldsentence = g.sentence;
  bool olddeathPenalty =
      g.deathPenalty && laws[Law.deathPenalty] != DeepAlignment.eliteLiberal;
  g.sentence = 0;
  g.deathPenalty = false;

  List<Crime> deathPenaltyCrimes = [
    Crime.murder,
    Crime.treason,
    if (laws[Law.flagBurning] == DeepAlignment.archConservative)
      Crime.flagBurning,
  ];

  if (!lenient &&
      (g.wantedForCrimes.entries.any(
            (e) => deathPenaltyCrimes.contains(e.key) && e.value > 0,
          ) ||
          laws[Law.deathPenalty] == DeepAlignment.archConservative)) {
    g.deathPenalty = switch (laws[Law.deathPenalty]) {
      DeepAlignment.archConservative => true,
      DeepAlignment.conservative => !oneIn(3),
      DeepAlignment.moderate => oneIn(2),
      DeepAlignment.liberal => oneIn(5),
      _ => false,
    };
  }

  for (var e in g.wantedForCrimes.entries) {
    g.wantedForCrimes[e.key] = min(10, e.value);
  }

  //CALC TIME
  if (!g.deathPenalty) {
    void lifeOrTime(bool giveTime, int months, int life, Crime crime) {
      int count = g.wantedForCrimes[crime]!;
      if (count == 0) return;
      life = life * count;
      months = months * count;
      if (giveTime && g.sentence >= 0) {
        g.sentence += months;
      } else {
        g.sentence = min(g.sentence - life, -life);
      }
    }

    void time(int months, Crime crime) {
      if (g.sentence >= 0) {
        g.sentence += months * g.wantedForCrimes[crime]!;
      }
    }

    time(36 + lcsRandom(18), Crime.kidnapping);
    time(1 + lcsRandom(4), Crime.theft);
    time(6 + lcsRandom(7), Crime.grandTheftAuto);
    time(1 + lcsRandom(13), Crime.dataTheft);
    time(1 + lcsRandom(13), Crime.embezzlement);
    time(6 + lcsRandom(25), Crime.creditCardFraud);
    time(3 + lcsRandom(12), Crime.unlawfulBurial);
    time(1 + lcsRandom(6), Crime.prostitution);
    time(1, Crime.disturbingThePeace);
    time(1, Crime.publicNudity);
    time(1, Crime.harboring);
    time(12 + lcsRandom(100), Crime.racketeering);

    // How illegal is marijuana?
    time(switch (laws[Law.drugs]) {
      DeepAlignment.archConservative => 3 + lcsRandom(360),
      DeepAlignment.conservative => 3 + lcsRandom(120),
      DeepAlignment.moderate => 3 + lcsRandom(12),
      _ => 0,
    }, Crime.drugDistribution);

    time(1, Crime.breakingAndEntering);
    time(60 + lcsRandom(181), Crime.terrorism);
    time(30 + lcsRandom(61), Crime.bankRobbery);
    time(30 + lcsRandom(61), Crime.juryTampering);
    time(30 + lcsRandom(61), Crime.aidingEscape);
    time(3 + lcsRandom(16), Crime.escapingPrison);
    time(1 + lcsRandom(1), Crime.resistingArrest);
    time(6 + lcsRandom(1), Crime.extortion);

    time(4 + lcsRandom(3), Crime.unlawfulSpeech);
    time(1, Crime.vandalism);
    time(12 + lcsRandom(12), Crime.arson);
    time(3 + lcsRandom(1), Crime.assault);
    switch (laws[Law.flagBurning]) {
      case DeepAlignment.archConservative:
        lifeOrTime(oneIn(2), 120 + lcsRandom(241), 1, Crime.flagBurning);
      case DeepAlignment.conservative:
        time(36, Crime.flagBurning);
      case DeepAlignment.moderate:
        time(1, Crime.flagBurning);
      default:
        break;
    }

    lifeOrTime(
      lcsRandom(4) - g.wantedForCrimes[Crime.murder]! > 0,
      120 + lcsRandom(241),
      1,
      Crime.murder,
    );
    lifeOrTime(true, 0, 1, Crime.treason);
    if (lenient && g.sentence != -1) g.sentence ~/= 2;
    if (lenient && g.sentence == -1) g.sentence = 240 + lcsRandom(120);
  }
  //LENIENCY AND CAPITAL PUNISHMENT DON'T MIX
  else if (g.deathPenalty && lenient) {
    g.deathPenalty = false;
    g.sentence = -1;
  }

  //MENTION LENIENCY
  if (lenient) {
    mvaddstrc(
      5,
      1,
      lightGray,
      "During sentencing, the judge grants some leniency.",
    );

    await getKey();
  }

  //MENTION SENTENCE
  if (olddeathPenalty) {
    g.deathPenalty = true;
    g.sentence = 3;
    mvaddstrc(
      7,
      1,
      red,
      "{name}, your previous death sentence will be carried out.",
      params: {"name": g.properName},
    );

    await getKey();

    mvaddstrc(
      9,
      1,
      lightGray,
      "The execution is scheduled to occur three months from now.",
    );

    await getKey();
  } else if (g.deathPenalty) {
    g.sentence = 3;
    setColor(yellow, background: darkRed);
    mvaddstr(
      7,
      1,
      "{name}, you are sentenced to DEATH!",
      params: {"name": g.properName},
    );

    await getKey();

    mvaddstrc(
      9,
      1,
      lightGray,
      "The execution is scheduled to occur three months from now.",
    );

    await getKey();
  }
  // Don't give a time-limited sentence if they already have a life sentence.
  else if ((g.sentence >= 0 && oldsentence < 0) ||
      (g.sentence == 0 && oldsentence > 0)) {
    g.sentence = oldsentence;
    mvaddstrc(
      7,
      1,
      lightGray,
      "{name}, the court sees no need to add to your existing sentence.",
      params: {"name": g.properName},
    );
    mvaddstr(
      8,
      1,
      "You will be returned to prison to resume serving your time.",
    );

    await getKey();
  } else if (g.sentence == 0) {
    mvaddstrc(
      7,
      1,
      lightGray,
      "{name}, you are sentenced to time served.  You are free to go.",
      params: {"name": g.properName},
    );

    await getKey();
  } else {
    if (g.sentence >= 36) g.sentence -= g.sentence % 12;

    mvaddstrc(
      7,
      1,
      lightGray,
      "{name}, you are sentenced to ",
      params: {"name": g.properName},
    );
    if (g.sentence > 1200) g.sentence ~/= -1200;

    if (g.sentence <= -1) {
      if (g.sentence < -1) {
        addstr(
          "{lifeTerms} consecutive life terms in prison",
          params: {"lifeTerms": -g.sentence},
        );

        // Don't bother saying this if the convicted already has one or
        // more life sentences. Makes the 'consecutively' and 'concurrently'
        // statements later easier to tack on.
        if (oldsentence >= 0) {
          addstr(".");

          await getKey();

          mvaddstr(
            9,
            1,
            "Have a nice day, {name}.",
            params: {"name": g.properName},
          );
        }
      } else {
        mvaddstr(
          9,
          1,
          "{years} years in prison",
          params: {"years": (g.sentence ~/ 12).toString()},
        );
      }
    } else if (g.sentence >= 36) {
      addstr(
        "{years} years in prison",
        params: {"years": (g.sentence ~/ 12).toString()},
      );
    } else {
      final sentenceTemplate = g.sentence == 1
          ? "{months} month in prison"
          : "{months} months in prison";
      addstr(sentenceTemplate, params: {"months": g.sentence.toString()});
    }

    // Mash together compatible sentences.
    if ((g.sentence > 0 && oldsentence > 0) ||
        (g.sentence < 0 && oldsentence < 0)) {
      addstr(",");
      move(8, 1);
      if (lenient) {
        if (oldsentence.abs() > g.sentence.abs()) {
          g.sentence = oldsentence;
        }
        addstr("to be served concurrently with your existing sentence.");
      } else {
        g.sentence += oldsentence;
        addstr("to be served consecutively with your existing sentence.");
      }
    } else {
      addstr(".");
    }

    await getKey();
  }
}
