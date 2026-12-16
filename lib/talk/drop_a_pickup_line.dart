import 'package:collection/collection.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/difficulty.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Future<bool> doYouComeHereOften(Creature a, Creature tk) async {
  clearSceneAreas();
  setColor(white);
  addparagraph(9, 1, "{name} says, ", params: {"name": a.name});
  setColor(lightGreen);
  int line;
  if (noProfanity) {
    line = lcsRandom(3);
    switch (line) {
      case 0:
        addparagraph(console.y, 1, "\"[What church do you go to?]\"");
      case 1:
        addparagraph(console.y, 1, "\"[Will you marry me?]\"");
      case 2:
        addparagraph(
          console.y,
          1,
          "\"[Do you believe in abstinence education?]\"",
        );
    }
  } else {
    line = lcsRandom(47);
    switch (line) {
      case 0:
        addparagraph(
          console.y,
          1,
          "\"Hey baby, you're kinda ugly.  I like that.\"",
        );
      case 1:
        addparagraph(
          console.y,
          1,
          "\"I lost my phone number.  Could I have yours?\"",
        );
      case 2:
        addparagraph(console.y, 1, "\"Hey, you wanna go rub one off?\"");
      case 3:
        String honey = switch (tk.gender) {
          Gender.female => "honey",
          Gender.male => "boy",
          _ => "buddy",
        };
        addparagraph(
          console.y,
          1,
          "\"Hot damn.  You're built like a brick shithouse, {honey}.\"",
          params: {"honey": honey},
        );
      case 4:
        addparagraph(
          console.y,
          1,
          "\"I know I've seen you on the back of a milk carton, ",
        );
        addparagraph(console.y, 1, "cuz you've been missing from my life.\"");
      case 5:
        addparagraph(console.y, 1, "\"I'm big where it counts.\"");
      case 6:
        String girl = switch (tk.gender) {
          Gender.male => "boy",
          Gender.female => "girl",
          _ => "yo",
        };
        addparagraph(
          console.y,
          1,
          "\"Daaaaaamn {girl}, I want to wrap your legs around my face and ",
          params: {"girl": girl},
        );
        addparagraph(console.y, 1, "wear you like a feed bag!\""); // Bill Hicks
      case 7:
        if (a.gender == Gender.male) {
          addparagraph(
            console.y,
            1,
            "\"Let's play squirrel.  I'll bust a nut in your hole.\"",
          );
        } else if (tk.gender == Gender.male) {
          addparagraph(
            console.y,
            1,
            "\"Let's play squirrel.  I'll let you bust a nut in my hole.\"",
          );
        } else {
          // Female to female
          addparagraph(
            console.y,
            1,
            "\"Let's flip a coin.  Heads, you're mine, tails, I'm yours.\"",
          );
        }
      case 8:
        addparagraph(
          console.y,
          1,
          "\"You know, if I were you, I'd have sex with me.\"",
        );
      case 9:
        String chick = switch (tk.gender) {
          Gender.male => "guy",
          Gender.female => "chick",
          _ => "person",
        };
        addparagraph(
          console.y,
          1,
          "\"You don't sweat much for a fat {chick}.\"",
          params: {"chick": chick},
        );
      case 10:
        addparagraph(
          console.y,
          1,
          "\"Fuck me if I'm wrong but you want to kiss me, right?\"",
        );
      case 11:
        if (a.gender == Gender.male) {
          addparagraph(console.y, 1, "\"Are you a communist?");
          addparagraph(
            console.y,
            1,
            "'Cause you're inspiring an uprising in my lower class.\"",
          );
        } else if (tk.gender == Gender.male) {
          addparagraph(console.y, 1, "\"Are you a communist?");
          addparagraph(
            console.y,
            1,
            "'Cause I seem to be inspiring an uprising in your lower class.\"",
          );
        } else {
          addparagraph(console.y, 1, "\"Are you a communist?");
          addparagraph(
            console.y,
            1,
            "'Cause you're bringing some heat to my lower class.\"",
          );
        }
      case 12:
        addparagraph(
          console.y,
          1,
          "\"Let's play trains...  you can sit on my face and I will chew chew chew.\"",
        );
      case 13:
        addparagraph(console.y, 1, "\"Is it hot in here or is it just you?\"");
      case 14:
        addparagraph(
          console.y,
          1,
          "\"I may not be Fred Flintstone, but I can make your bed rock!\"",
        );
      case 15:
        addparagraph(
          console.y,
          1,
          "\"What do you say we go behind a rock and get a little boulder?\"",
        );
      case 16:
        String panties = switch (tk.gender) {
          Gender.male => "briefs",
          Gender.female => "panties",
          _ => "underwear",
        };
        addparagraph(
          console.y,
          1,
          "\"Do you have stars on your {panties}?  Your ass is outta this world!\"",
          params: {"panties": panties},
        );
      case 17:
        addparagraph(
          console.y,
          1,
          "\"Those pants would look great on the floor of my bedroom.\"",
        );
      case 18:
        addparagraph(
          console.y,
          1,
          "\"If I said you had a nice body, would you hold it against me?\"",
        );
      case 19:
        addparagraph(
          console.y,
          1,
          "\"Are you tired?  You've been running around in my thoughts all day.\"",
        );
      case 20:
        addparagraph(
          console.y,
          1,
          "\"If I could change the alphabet baby, I would put the U and I together!\"",
        );
      case 21:
        addparagraph(
          console.y,
          1,
          "\"Your lips look sweet.  Can I taste them?\"",
        );
      case 22:
        addparagraph(console.y, 1, "\"Nice shoes.  Wanna fuck?\"");
      case 23:
        addparagraph(
          console.y,
          1,
          "\"Your sexuality makes me nervous and this frustrates me.\"",
        );
      case 24:
        addparagraph(
          console.y,
          1,
          "\"Are you Jamaican?  Cuz Jamaican me horny.\"",
        );
      case 25:
        if (a.gender == Gender.female && tk.gender == Gender.male) {
          addparagraph(
            console.y,
            1,
            "\"Hey pop tart, fancy coming in my toaster of love?\"",
          );
        } else if (a.gender == Gender.male && tk.gender == Gender.female) {
          addparagraph(
            console.y,
            1,
            "\"Hey, fancy letting my pop tart into your toaster of love?\"",
          );
        } else {
          addparagraph(console.y, 1, "\"Bi~ the way, are you free tonight?\"");
        }
      case 26:
        addparagraph(
          console.y,
          1,
          "\"Wanna play army?  You lie down and I'll blow you away.\"",
        );
      case 27:
        addparagraph(console.y, 1, "\"Can I lick your forehead?\"");
      case 28:
        addparagraph(
          console.y,
          1,
          "\"I have a genital rash.  Will you rub this ointment on me?\"",
        );
      case 29:
        addparagraph(console.y, 1, "\"What's your sign?\"");
      case 30:
        addparagraph(console.y, 1, "\"Do you work for the post office? ");
        if (a.gender == Gender.male) {
          addparagraph(
            console.y,
            1,
            "Because I could have sworn you were checking out my package.\"",
          );
        } else if (tk.gender == Gender.male) {
          addparagraph(
            console.y,
            1,
            "Because I can't help but check out your package.\"",
          );
        } else {
          addparagraph(
            console.y,
            1,
            "\"Because I could have sworn you were checking out my packages.\"",
          );
        }
      case 31:
        addparagraph(
          console.y,
          1,
          "\"I'm not the most attractive person in here, ",
        );
        addparagraph(console.y, 1, "but I'm the only one talking to you.\"");
      case 32:
        addparagraph(
          console.y,
          1,
          "\"Hi.  I suffer from amnesia.  Do I come here often?\"",
        );
      case 33:
        addparagraph(
          console.y,
          1,
          "\"I'm new in town.  Could you give me directions to your apartment?\"",
        );
      case 34:
        addparagraph(console.y, 1, "\"Stand still so I can pick you up!\"");
      case 35:
        addparagraph(
          console.y,
          1,
          "\"Your daddy must have been a baker, cuz you've got a nice set of buns.\"",
        );
      case 36:
        addparagraph(
          console.y,
          1,
          "\"If you were a laser, you'd be set on 'stunning'.\"",
        );
      case 37:
        addparagraph(
          console.y,
          1,
          "\"Is that a keg in your pants?  Cuz I'd love to tap that ass.\"",
        );
      case 38:
        addparagraph(
          console.y,
          1,
          "\"If I could be anything, I'd love to be your bathwater.\"",
        );
      case 39:
        addparagraph(
          console.y,
          1,
          "\"Stop, drop and roll, baby.  You are on fire.\"",
        );
      case 40:
        if (a.gender == Gender.male) {
          addparagraph(console.y, 1, "\"Do you want to see something swell?\"");
        } else {
          addparagraph(console.y, 1, "\"I'd love to see something swell.\"");
        }
      case 41:
        addparagraph(
          console.y,
          1,
          "\"Excuse me.  Do you want to fuck or should I apologize?\"",
        );
      case 42:
        addparagraph(
          console.y,
          1,
          "\"Say, did we go to different schools together?\"",
        );
      case 43:
        addparagraph(console.y, 1, "\"You smell...  Let's go take a shower.\"");
      case 44:
        addparagraph(console.y, 1, "\"Roses are red, violets are blue,");
        addparagraph(console.y, 1, "All my base, are belong to you.\"");
      case 45:
        addparagraph(
          console.y,
          1,
          "\"Did it hurt when you fell from heaven?\"",
        );
      case 46:
        addparagraph(
          console.y,
          1,
          "\"Holy shit you're hot!  I want to have sex with you RIGHT NOW.\"",
        );
    }
  }

  int y = console.y + 1;

  await getKey();

  int difficulty = Difficulty.challenging;
  if (tk.type.majorEnemy) {
    difficulty = Difficulty.heroic;
  }

  // Liberals a little more sexually liberated
  if (tk.align == Alignment.liberal) {
    difficulty += DifficultyModifier.aLittleEasier;
  } else if (tk.align == Alignment.conservative) {
    difficulty += DifficultyModifier.aLittleHarder;
  }

  // 20% chance the target is allured by nudity, 80% chance they're scandalized
  if (a.indecent) {
    if (!oneIn(5)) {
      difficulty += DifficultyModifier.aLotHarder;
    } else {
      difficulty += DifficultyModifier.aLotEasier;
    }
  }

  // Penalty for lgbt seduction attempts based on lgbt laws
  // Exemptions:
  // - Any Liberal target
  // - Non-binary targets
  // - Transgender targets
  int lgbtPenalty = 0;
  bool sameSex = a.gender.simplified == tk.gender.simplified;
  bool trans =
      a.gender != a.genderAssignedAtBirth || a.gender == Gender.nonbinary;
  bool targetIsTrans =
      tk.gender != tk.genderAssignedAtBirth || tk.gender == Gender.nonbinary;
  bool targetIsLiberal = tk.align == Alignment.liberal;
  if ((sameSex || trans) && !targetIsLiberal && !targetIsTrans && !oneIn(10)) {
    lgbtPenalty = switch (politics.laws[Law.lgbtRights]!) {
      DeepAlignment.archConservative => DifficultyModifier.aLotHarder,
      DeepAlignment.conservative => DifficultyModifier.moderatelyHarder,
      DeepAlignment.moderate => DifficultyModifier.moderatelyHarder,
      DeepAlignment.liberal => DifficultyModifier.aLittleHarder,
      DeepAlignment.eliteLiberal => 0,
    };
    if (sameSex && trans) lgbtPenalty ~/= 2;
    if (tk.align == Alignment.moderate) lgbtPenalty ~/= 2;
    if (trans && a.skillCheck(Skill.disguise, Difficulty.challenging)) {
      lgbtPenalty ~/= 2;
    }
    difficulty += lgbtPenalty;
  } else if (trans && targetIsTrans) {
    difficulty += DifficultyModifier.aLotEasier;
  }

  // Age mechanics taken from Terra Vitae
  if (a.age > tk.age) {
    difficulty += (a.age - tk.age) ~/ 5 - 1;
  } else {
    difficulty += (tk.age - a.age) ~/ 10 - 1;
  }

  int result = a.skillRoll(Skill.seduction);
  bool succeeded = result >= difficulty;
  if ((tk.seduced && tk.hireId == a.id) ||
      datingSessions.any((d) => d.lcsMember == a && d.dates.contains(tk))) {
    succeeded = true;
  } else if (poolAndProspects.contains(tk)) {
    succeeded = false;
  }
  if ((tk.type.animal && !animalsArePeopleToo && !a.type.animal) ||
      tk.type.tank) {
    setColor(white);
    addparagraph(
      y,
      1,
      "{name} says,",
      params: {"name": localizedCreatureName(tk)},
    );
    y = console.y;
    move(y, 1);
    setColor(red);
    if (tk.type.tank) {
      addstr(
        "{name} shakes its turret a firm 'no'.",
        params: {"name": localizedCreatureName(tk)},
      );
    } else if (tk.type.dog) {
      switch (lcsRandom(3)) {
        case 0:
          addstr("\"No! Wrong! I'm a dog!! Jesus.\"");
        case 1:
          addstr("\"What?! Ugh, I'm going to toss my kibble.\"");
        case 2:
          addstr("\"Okay, you need to stop petting me now.\"");
      }
      tk.align = Alignment.conservative;
      tk.isWillingToTalk = false;
    } else if (tk.type.id == CreatureTypeIds.genetic) {
      switch (lcsRandom(8)) {
        case 0:
          addstr("\"Foolish human!\"");
        case 1:
          addstr("\"Never thought I'd hear that...\"");
        case 2:
          addstr("\"STRANGER DANGER.\"");
        case 3:
          addstr("\"I am not laughing, mortal!\"");
        case 4:
          addstr("\"Gag!\"");
        case 5:
          addstr("\"You would make jokes with the likes of me?!\"");
        case 6:
          addstr("\"I am above such mortal sins!\"");
        case 7:
          addstr("\"You foul, disgusting human...!\"");
      }
      tk.align = Alignment.conservative;
      tk.isWillingToTalk = false;
    } else {
      addstr(
        "{name} doesn't quite pick up on the subtext.",
        params: {"name": localizedCreatureName(tk)},
      );
    }

    await getKey();

    return true;
  }

  a.train(Skill.seduction, 10);

  if (a.clothing.type.police && tk.type.id == CreatureTypeIds.sexWorker) {
    setColor(white);
    addparagraph(
      y,
      1,
      "{name} responds, ",
      params: {"name": localizedCreatureName(tk)},
    );
    y = console.y;
    setColor(red);
    move(y++, 1);

    String guyGirl = switch (a.gender) {
      Gender.male => "guy",
      Gender.female => "girl",
      _ => "person",
    };

    addstr(
      [
        "\"Dirty. You know that's illegal, officer.\"",
        "\"Sorry, I don't date cops.\"",
        "\"I think you've mistaken me for someone else, sir.\"",
        "\"I'm not that kind of {guyGirl}, officer.\"",
        "\"Nope. I don't do police roleplay.\"",
        "\"I'm not interested, officer.\"",
        "\"Um, officer, isn't that illegal?\"",
      ].random,
      params: {"guyGirl": guyGirl},
    );

    await getKey();

    tk.isWillingToTalk = false;
  } else if (tk.name == "Prisoner") {
    setColor(white);
    addparagraph(
      y,
      1,
      "{name} responds, ",
      params: {"name": localizedCreatureName(tk)},
    );
    y = console.y;
    move(y++, 1);
    setColor(red);
    addstr(
      [
        "\"I don't even know who the fuck you are.\"",
        "\"Weird.\"",
        "\"This is a prison, Hoss.\"",
        "\"What the fuck?\"",
        "\"That's hot.\"",
        "\"Why are you talking to me?\"",
        "\"Get a load of this idiot.\"",
      ].random,
    );

    await getKey();

    tk.isWillingToTalk = false;
  } else if (succeeded || tk.type.id == CreatureTypeIds.sexWorker) {
    String responds = "responds";
    if (a.indecent) {
      responds = "openly stares";
    }
    setColor(white);
    addparagraph(
      y,
      1,
      "{name} {response}",
      params: {
        "name": localizedCreatureName(tk),
        "response": LcsI18n.tr(responds),
      },
    );
    y = console.y;
    setColor(lightBlue);
    move(y++, 1);

    if (noProfanity) {
      switch (line) {
        case 0:
          addstr("\"[I go to your church.]\"");
        case 1:
          addstr("\"[Yes.]\"");
        case 2:
          addstr("\"[Yes.  Yes, I do.]\"");
      }
    } else {
      switch (line) {
        //LIMIT          :-----------------------------------------------------------------------------:
        case 0:
          addstr("\"You're not so cute yourself.  Wanna get a room?\"");
        case 1:
          addstr("\"How sweet!  You can call me tonight...\"");
        case 2:
          addstr("\"You bet, baby.\"");
        case 3:
          addstr(
            "\"He he, I'll let that one slide.  Besides, I like country folk...\"",
          );
        case 4:
          addstr("\"That's sick.  I can do sick tonight.\"");
        case 5:
          addstr("\"Oooo, let me see!\"");
        case 6:
          addstr(
            "\"Wow, looks like I'm going to have to reward creativity tonight!\"",
          );
        case 7:
          if (a.gender == Gender.male) {
            addstr("\"Winter's coming.  You'd better bust more than one.\"");
          } else if (tk.gender == Gender.male) {
            addstr("\"Winter's coming.  I'd better bust more than one.\"");
          } else {
            addstr("\"Your coin or mine?\"");
          }
        case 8:
          addstr("\"But you're not, so the pleasure's all mine.\"");
        case 9:
          addstr("\"Just wait until tonight, baby.\"");
        case 10:
          addstr("\"You're wrong.\"");
        case 11:
          addstr("\"Sounds like conditions are right for me");
          mvaddstr(y++, 1, "to seize your means of reproduction.\"");
        case 12:
          if (tk.gender == Gender.male) {
            addstr("\"All aboard, but you better not bite!\"");
          } else {
            addstr("\"Oooo, all aboard baby!\"");
          }
        case 13:
          if (a.gender == Gender.male) {
            addstr("\"Not as hot as we'll be tonight you rake.\"");
          } else {
            addstr("\"Not as hot as we'll be tonight you slut.\"");
          }
        case 14:
          addstr("\"Goober.  You wanna hook up tonight?\"");
        case 15:
          addstr("\"Oooo, we should get stoned too!  He he.\"");
        case 16:
          if (tk.gender == Gender.male) {
            addstr("\"I'd be glad to whip out my rocket if you want a ride.\"");
          } else if (a.gender == Gender.male) {
            addstr(
              "\"You'll have to whip out your rocket to get some.  Let's do it.\"",
            );
          } else {
            addstr("\"Oh yeah?  Why don't you let me show you the moon.\"");
          }
        case 17:
          addstr("\"So would my underwear.\"");
        case 18:
          addstr("\"Yeah, and you're going to repay me tonight.\"");
        case 19:
          addstr("\"Then stop *thinking* about it and come over tonight.\"");
        case 20:
          if (tk.gender == Gender.male || a.gender == Gender.male) {
            addstr(
              "\"As long as you put a condom between them, I'm all for it.\"",
            );
          } else {
            addstr(
              "\"As long as you handle your letters with care, I'm all for it.\"",
            );
          }
        case 21:
          if (tk.gender == Gender.female) {
            addstr("\"Sure, but you can't use your mouth.\"");
          } else if (a.gender == Gender.female) {
            addstr("\"I'm more interested in your lips, my dear.\"");
          } else {
            addstr(
              "\"I think that one's meant to be used on girls, ya goof.\"",
            );
          }
        case 22:
          switch (lcsRandom(3)) {
            case 0:
              addstr("\"I hope you don't have a foot fetish, but I'm game.\"");
            case 1:
              addstr("\"Want me to keep 'em on in bed?\"");
            case 2:
              addstr("\"Hell yeah, and your shoes are pretty cute too.\"");
          }
        case 23:
          addstr("\"My sex could do even more.\"");
        case 24:
          addstr(
            "\"Let me invite you to visit my island paradise.  Tonight.\"",
          );
        case 25:
          if (a.gender != tk.gender) {
            addstr("\"Oh, man...  just don't tell anybody I'm seeing you.\"");
          } else {
            addstr("\"Tonight?  I can make space for a gay old time.\"");
          }
        case 26:
          if (tk.genderAssignedAtBirth == Gender.male) {
            addstr(
              "\"I hope we're shooting blanks, soldier.  I'm out of condoms.\"",
            );
          } else {
            addstr(
              "\"I'm not packing that kind of equipment, soldier, but I'm game.\"",
            );
          }
        case 27:
          addstr("\"You can lick all my decals off, baby.\"");
        case 28:
          addstr("\"Only if I'm not allowed to use my hands.\"");
        case 29:
          addstr("\"The one that says 'Open All Night'.\"");
        case 30:
          if (a.gender == Gender.male) {
            addstr(
              "\"It looks like a letter bomb to me.  Let me blow it up.\"",
            );
          } else if (tk.gender == Gender.male) {
            addstr("\"It might be a letter bomb.  Why don't you blow it up?\"");
          } else {
            addstr(
              "\"They seem like a good weight, but I'm sure I can hold them.\"",
            );
          }
        case 31:
          addstr("\"Hey, I could do better.  But I'm feeling cheap tonight.\"");
        case 32:
          addstr("\"Yeah.  I hope you remember the lube this time.\"");
        case 33:
          addstr(
            "\"But if we use a hotel, you won't get shot by an angry spouse tonight.\"",
          );
        case 34:
          addstr("\"I think you'll appreciate the way I move after tonight.\"");
        case 35:
          if (tk.gender == Gender.male) {
            addstr(
              "\"And my mother was a butcher.  Want to taste my sausage?\"",
            );
          } else {
            addstr("\"They make a yummy bedtime snack.\"");
          }
        case 36:
          addstr(
            "\"Oh..  oh, God.  I can't believe I'm going to date a Trekkie.\"",
          );
        case 37:
          addstr(
            "\"Oh, it isn't safe for you to drive like that.  You'd better stay the night.\"",
          );
        case 38:
          addstr("\"Come over tonight and I can show you what it's like.\"");
        case 39:
          addstr("\"I'll stop, drop and roll if you do it with me.\"");
        case 40:
          if (a.gender == Gender.male) {
            addstr("\"I'd rather feel something swell.\"");
          } else if (tk.gender == Gender.male) {
            addstr("\"I'd rather let you feel something swell.\"");
          } else {
            addstr(
              "\"Can't help you there, but I can show you something slick.\"",
            );
          }
        case 41:
          addstr("\"You can apologize later if it isn't any good.\"");
        case 42:
          addstr(
            "\"Yeah, and we tonight can try different positions together.\"",
          );
        case 43:
          addstr("\"Don't you like it dirty?\"");
        case 44:
          addstr(
            "\"It's you!!  Somebody set up us the bomb.  Move 'Zig'.  For great justice.\"",
          );
        case 45:
          String aSuccubus = switch (tk.gender) {
            Gender.male => "an incubus",
            _ => "a succubus",
          };
          addstr(
            "\"Actually I'm {demon} from hell, and you're my next victim.\"",
            params: {"demon": LcsI18n.tr(aSuccubus)},
          );
        case 46:
          addstr(
            "\"Can you wait a couple hours?  I got 6 other people to fuck first.\"",
          );
      }
    }

    await getKey();

    mvaddstrc(
      ++y,
      1,
      white,
      "{name1} and {name2} make plans for tonight.",
      params: {"name1": a.name, "name2": tk.name},
    );

    await getKey();

    if (!poolAndProspects.contains(tk)) {
      DatingSession? newd = datingSessions.firstWhereOrNull(
        (element) => element.lcsMember == a,
      );
      if (newd == null) {
        newd = DatingSession(a.id, a.location!.city);
        datingSessions.add(newd);
      }

      tk.nameCreature();

      tk.location = tk.workLocation;
      tk.base = a.base;

      newd.dates.add(tk);
    }

    encounter.remove(tk);
  } else {
    if (a.indecent) {
      setColor(white);
      addparagraph(
        y,
        1,
        "{name} looks away",
        params: {"name": localizedCreatureName(tk)},
      );
      y = console.y;
    } else {
      setColor(white);
      addparagraph(
        y,
        1,
        "{name} responds",
        params: {"name": localizedCreatureName(tk)},
      );
      y = console.y;
    }
    setColor(red);
    move(y++, 1);
    if (tk.type.id == CreatureTypeIds.corporateCEO) {
      if (a.gender != Gender.male) {
        addstr("\"I'm a happily married man, sweetie.\"");
      } else {
        addstr("\"This ain't Brokeback Mountain, son.\"");
      }
    } else if (tk.type.id == CreatureTypeIds.president) {
      addstr("\"The last thing I need is another sex scandal.\"");
    } else if (noProfanity) {
      switch (line) {
        case 0:
          if (tk.align == Alignment.liberal) {
            addstr("\"[A different one.]\"");
          } else {
            addstr(
              "\"{churchName}. Why?\"",
              params: {"churchName": randomChurchName()},
            );
          }
        case 1:
          if (tk.align == Alignment.liberal) {
            addstr("\"[No.]\"");
          } else {
            addstr("\"Bless your heart.\"");
          }
        case 2:
          if (tk.align == Alignment.liberal) {
            addstr("\"[No.]\"");
          } else {
            addstr("\"Doesn't everyone?\"");
          }
      }
    } else if (lgbtPenalty > 0 &&
        tk.align == Alignment.conservative &&
        oneIn(2)) {
      String response = LcsI18n.tr("Somethin's kinda buggin' me.");
      if (sameSex) {
        String gay;
        String aLesbian;
        String gayPeople;
        String gays;
        String cologne;
        String guys;
        if (a.gender == Gender.female) {
          gay = "lesbian";
          aLesbian = "a lesbian";
          gayPeople = "lesbians";
          gays = "lesbians";
          cologne = "perfume";
          guys = "girls";
        } else {
          gay = "gay";
          aLesbian = "gay";
          gayPeople = "gay people";
          gays = "gays";
          cologne = "cologne";
          guys = "guys";
        }

        response = [
          LcsI18n.tr("With you? How progressive."),
          LcsI18n.tr("Did somebody tell you I'm gay? 'Cause I'm not."),
          LcsI18n.tr("I'm not interested."),
          LcsI18n.processString("I like {people}.", {
            "people": LcsI18n.tr(a.gender == Gender.female ? "guys" : "girls"),
          }),
          LcsI18n.tr("I don't swing that way."),
          LcsI18n.processString(
            "Wait, with {person}? I... I could, but... no.",
            {"person": LcsI18n.tr(a.gender.manWomanWithIndefiniteArticle)},
          ),
          LcsI18n.processString(
            "Damn it, I told {name}, my {era} era was only a phase!",
            {"name": firstName(), "era": LcsI18n.tr(gay)},
          ),
          "Jesus...",
          LcsI18n.processString(
            "Lord save me from these {people} sayin' weird things.",
            {"people": LcsI18n.tr(gayPeople)},
          ),
          LcsI18n.processString("Y'all {people} need Jesus.", {
            "people": LcsI18n.tr(gayPeople),
          }),
          LcsI18n.processString(
            "Jesus, not again! It's gotta be my {cologne}, {people} are all over me!",
            {"cologne": LcsI18n.tr(cologne), "people": LcsI18n.tr(gays)},
          ),
          LcsI18n.tr("I'm not gay."),
          LcsI18n.tr("I'm only bi when I'm drunk, and I'm not drunk."),
          LcsI18n.tr("Heh, that's funny. And gay."),
          LcsI18n.processString(
            "No no no no, I'm not {person}, I'm not {person}, I swear!",
            {"person": LcsI18n.tr(aLesbian)},
          ),
          LcsI18n.processString(
            "Hot damn! {person} is into me! I'm not even into {people}.",
            {
              "person": capitalize(
                LcsI18n.tr(a.gender.manWomanWithIndefiniteArticle),
              ),
              "people": LcsI18n.tr(guys),
            },
          ),
          LcsI18n.processString(
            "Great. The only person willing to be with me is {person}.",
            {"person": LcsI18n.tr(a.gender.manWomanWithIndefiniteArticle)},
          ),
          LcsI18n.tr("I'm straight."),
          LcsI18n.processString("Huh. {people}.", {
            "people": capitalize(LcsI18n.tr(gayPeople)),
          }),
          LcsI18n.processString("I like {people}.", {
            "people": LcsI18n.tr(a.gender == Gender.female ? "men" : "ladies"),
          }),
        ].random;
      } else if (trans) {
        Gender perceivedGender = forceGenderBinary(a.gender);
        String guyGirl = switch (perceivedGender) {
          Gender.male => "guy",
          Gender.female => "girl",
          _ => "person",
        };
        String guyGirlPlural = switch (perceivedGender) {
          Gender.male => "guys",
          Gender.female => "girls",
          _ => "people",
        };
        response = [
          LcsI18n.processString(
            "Jesus. Why are you trans {people} so fuckin' hot? Get outta here.",
            {"people": LcsI18n.tr(guyGirlPlural)},
          ),
          LcsI18n.tr("Nah, I don't find you trans folks attractive."),
          LcsI18n.tr("You some kinda queer?"),
          LcsI18n.tr(
            "Ho, shit! I dig it, but you know... I could never be seen sayin' yes.",
          ),
          LcsI18n.tr("No, I'm no chaser."),
          LcsI18n.tr(
            "That's sweet of ye, but I like my gender as normative as possible.",
          ),
          LcsI18n.processString(
            "Huh. I dig it. But no, I'm not gonna date a trans {person}.",
            {"person": LcsI18n.tr(guyGirl)},
          ),
          LcsI18n.processString(
            "You're kinda hot for a trans {person}, but I ain't that brave.",
            {"person": LcsI18n.tr(guyGirl)},
          ),
          LcsI18n.tr("I'm not into that whole gender thing."),
          LcsI18n.tr(
            "I find your gender confusing and that makes me uncomfortable.",
          ),
          LcsI18n.tr(
            "Oh, uh... I don't think we can date, I don't have a pronoun.",
          ),
          if (a.genderAssignedAtBirth == Gender.female)
            LcsI18n.tr("Why's your hair so short?")
          else
            LcsI18n.tr("Why's your hair so long?"),
          LcsI18n.processString(
            "Heh, don't get hit on by a trans {person} every day.",
            {"person": LcsI18n.tr(guyGirl)},
          ),
          LcsI18n.tr(
            "I don't know what gender you are and that makes me kinda frustrated.",
          ),
          LcsI18n.tr(
            "Oh lawd have mercy, the libs are tryin' ta trans my gender.",
          ),
        ].random;
      }
      addstr("\"{response}\"", params: {"response": response});
    } else {
      switch (line) {
        case 0:
          setColor(white);
          addstr("\"You're such an asshole!\" <pouts>");
        case 1:
          setColor(white);
          addstr("\"Sure, here ya go...\" <writes wrong number>");
        case 2:
          setColor(white);
          addstr("\"I'm.. uh.. waiting for someone.\" <turns away>");
        case 3:
          setColor(white);
          addstr(
            "\"Go use a real bathroom, ya hick.\" <points towards bathroom>",
          );
        case 4:
          setColor(white);
          addstr("\"That was a very traumatic incident.\" <cries>");
        case 5:
          setColor(white);
          addstr("\"You're big everywhere, fatass.\" <laughs>");
        case 6:
          setColor(white);
          addstr("\"You're disgusting.\" <turns away>");
        case 7:
          setColor(white);
          if (a.gender == Gender.male || tk.gender == Gender.male) {
            addstr("\"You fuck squirrels?\" <looks dumbfounded>");
          } else {
            addstr("\"Huh?\" <looks dumbfounded>");
          }
        case 8:
          setColor(white);
          addstr(
            "\"So what you're saying is you masturbate a lot.\" <wags finger>",
          );
        case 9:
          setColor(white);
          addstr("\"You're a pig.\" <turns away>");
        case 10:
          setColor(white);
          addstr("\"Nice try, but no.\" <sticks out tongue>");
        case 11:
          setColor(white);
          addstr("\"Your game is as dead as your ideology.\" <turns away>");
        case 12:
          setColor(white);
          addstr("\"You look like a biter.\" <flinches>");
        case 13:
          setColor(white);
          addstr(
            "\"I'm way outta your league, scumbag.\" <grabs pepper spray>",
          );
        case 14:
          setColor(white);
          addstr("\"You still watch cartoons?\" <laughs>");
        case 15:
          setColor(white);
          addstr("\"I hate puns!  You suck at comedy.\" <frowns>");
        case 16:
          setColor(white);
          addstr(
            "\"Yes, I'm an alien, you inferior Earth scum.\" <reaches for ray gun>",
          );
        case 17:
          setColor(white);
          addstr("\"Not after I do this.\" <shits pants>");
        case 18:
          setColor(white);
          addstr("\"Yes, I can't stand liars.\" <crosses flabby arms>");
        case 19:
          setColor(white);
          addstr("\"I don't remember doing that.\" <looks confused>");
        case 20:
          setColor(white);
          addstr(
            "\"We got a kindergarten dropout over here!\" <points and laughs>",
          );
        case 21:
          setColor(white);
          addstr(
            "\"No, I don't want to infect anyone else with herpes.\" <sighs>",
          );
        case 22:
          setColor(white);
          addstr("\"Stop staring at my feet, you freak!\" <kicks you>");
        case 23:
          setColor(white);
          addstr("\"You're such a loser.\" <makes L sign on forehead>");
        case 24:
          setColor(white);
          addstr(
            "\"I'm about to put a voodoo curse on yo ass...\" <starts chanting>",
          );
        case 25:
          setColor(white);
          if (a.gender != tk.gender) {
            addstr(
              "\"I don't approve of your hi-carb diet.\" <starts ranting about nutrition>",
            );
          } else {
            addstr("\"Not even remotely.\" <starts ranting about work>");
          }
        case 26:
          setColor(white);
          addstr("\"Go back home to play with your G.I. Joe dolls.\" <scoffs>");
        case 27:
          setColor(white);
          addstr(
            "\"No, and stop acting like a lost puppy.\" <hisses like a cat>",
          );
        case 28:
          setColor(white);
          addstr("\"Jesus...\" <turns away>");
        case 29:
          setColor(white);
          addstr(
            "\"I don't believe in astrology, you ignoramus.\" <blinds you with science>",
          );
        case 30:
          setColor(white);
          if (a.gender == Gender.male) {
            addstr("\"Yes, and it's practically microscopic.\"");
            setColor(white);
            addstr(" <puts 2 fingers really close together>");
          } else if (tk.gender == Gender.male) {
            addstr("\"Keep your eyes to yourself.\"");
            setColor(white);
            addstr(" <turns away>");
          } else {
            setColor(white);
            addstr("\"These boxes aren't addressed to you.\" <turns away>");
          }
        case 31:
          setColor(white);
          addstr(
            "\"My spouse will be here soon to straighten things out.\" <looks for spouse>",
          );
        case 32:
          setColor(white);
          addstr("\"You're not my type.  I like sane people.\" <turns away>");
        case 33:
          setColor(white);
          addstr("\"Yes, here you go...\" <writes fake directions>");
        case 34:
          setColor(white);
          addstr("\"Gotta go!  Bye!\" <squirms away>");
        case 35:
          setColor(white);
          addstr("\"I don't do anal.\" <puts hands over butt>");
        case 36:
          setColor(white);
          addstr("\"Hey, look, a UFO!\" <ducks away>");
        case 37:
          setColor(white);
          addstr("\"Go home, you're drunk.\" <gestures away>");
        case 38:
          setColor(white);
          addstr("\"At least then you'd be liquidated.\" <stares intently>");
        case 39:
          setColor(white);
          addstr("\"Is that the best you can do?\" <looks bored>");
        case 40:
          setColor(white);
          addstr("\"Eew, no, gross.\" <turns away>");
        case 41:
          setColor(white);
          addstr("\"Just shove off.\" <turns away>");
        case 42:
          setColor(white);
          addstr("\"What on earth are you on about?\" <turns away>");
        case 43:
          setColor(white);
          addstr("\"Nothing works, I can't help it.\" <starts crying>");
        case 44:
          setColor(white);
          addstr("\"That meme is older than dirt.\" <shakes head>");
        case 45:
          setColor(white);
          addstr("\"Yes, now go away.\" <points to exit>");
        case 46:
          setColor(white);
          addstr("\"Touch me and you'll regret it.\" <crosses arms>");
      }
    }

    await getKey();

    tk.isWillingToTalk = false;
  }
  return false;
}

const List<String> churchNameFirstWords = [
  "Holy",
  "Sacred",
  "Abiding",
  "Faithful",
  "Eternal",
];

const List<String> churchNameSecondWords = [
  "Cross",
  "Hope",
  "Flame",
  "Family",
  "Refuge",
];

const List<String> churchNameThirdWords = [
  "Church",
  "Church",
  "Cathedral",
  "Temple",
  "Chapel",
];

const Set<String> _churchNameMasculineSecondWords = {"Refuge"};

const Map<String, String> _churchNameThirdCatalogKeys = {
  "Church": "Church (church name, feminine)",
  "Cathedral": "Cathedral (church name, feminine)",
  "Temple": "Temple (church name, masculine)",
  "Chapel": "Chapel (church name, feminine)",
};

const Map<String, String> _churchNameSecondCatalogKeys = {
  "Cross": "Cross (church name, feminine)",
  "Hope": "Hope (church name, feminine)",
  "Flame": "Flame (church name, feminine)",
  "Family": "Family (church name, feminine)",
  "Refuge": "Refuge (church name, masculine)",
};

const Map<String, String> _churchNameFeminineFirstCatalogKeys = {
  "Holy": "Holy (church name, feminine)",
  "Sacred": "Sacred (church name, feminine)",
  "Abiding": "Abiding (church name, feminine)",
  "Faithful": "Faithful (church name, feminine)",
  "Eternal": "Eternal (church name, feminine)",
};

const Map<String, String> _churchNameMasculineFirstCatalogKeys = {
  "Holy": "Holy (church name, masculine)",
  "Sacred": "Sacred (church name, masculine)",
  "Abiding": "Abiding (church name, masculine)",
  "Faithful": "Faithful (church name, masculine)",
  "Eternal": "Eternal (church name, masculine)",
};

String composeChurchName(String first, String second, String third) {
  final thirdCatalogKey = _churchNameThirdCatalogKeys[third];
  if (thirdCatalogKey == null) {
    throw ArgumentError.value(third, "third", "Unknown church name noun");
  }
  final secondCatalogKey = _churchNameSecondCatalogKeys[second];
  if (secondCatalogKey == null) {
    throw ArgumentError.value(second, "second", "Unknown church name noun");
  }
  final feminine = !_churchNameMasculineSecondWords.contains(second);
  final firstCatalogKey = (feminine
      ? _churchNameFeminineFirstCatalogKeys
      : _churchNameMasculineFirstCatalogKeys)[first];
  if (firstCatalogKey == null) {
    throw ArgumentError.value(first, "first", "Unknown church name modifier");
  }
  return LcsI18n.processString(
    "Generated church name: {first} {second} {third}",
    {
      "first": LcsI18n.tr(firstCatalogKey),
      "second": LcsI18n.tr(secondCatalogKey),
      "third": LcsI18n.tr(thirdCatalogKey),
    },
  );
}

String randomChurchName() {
  return composeChurchName(
    churchNameFirstWords.random,
    churchNameSecondWords.random,
    churchNameThirdWords.random,
  );
}
