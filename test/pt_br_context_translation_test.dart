import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/gender.dart';
import 'package:lcs_new_age/i18n/i18n.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';

import 'test_support.dart';

Map<String, String> _loadPortugueseCatalog() {
  final entries = <String, String>{};
  for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
    if (!RegExp(r'app_pt_BR_part\d+\.arb$').hasMatch(file.path)) continue;
    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final entry in decoded.entries) {
      if (entry.key.startsWith('@') || entry.value is! String) continue;
      entries[entry.key] = entry.value as String;
    }
  }
  return entries;
}

Map<String, String> _loadEnglishCatalog() {
  final entries = <String, String>{};
  for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
    if (!RegExp(r'app_en_US_part\d+\.arb$').hasMatch(file.path)) continue;
    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final entry in decoded.entries) {
      if (entry.key.startsWith('@') || entry.value is! String) continue;
      entries[entry.key] = entry.value as String;
    }
  }
  return entries;
}

Map<String, int> _placeholderCounts(String text) {
  final counts = <String, int>{};
  for (final match in RegExp(r'\{(\w+)\}').allMatches(text)) {
    final name = match.group(1)!;
    counts[name] = (counts[name] ?? 0) + 1;
  }
  return counts;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final englishCatalog = _loadEnglishCatalog();
  final catalog = _loadPortugueseCatalog();

  setUpAll(() async {
    await ensureGameDataLoaded();
    await LcsI18n.initialize('pt_BR');
  });
  tearDownAll(LcsI18n.reset);

  test('generated newspaper city names keep San Bernardino spelling', () {
    expect(sanBernardinoCity, equals('San Bernardino, CA'));
    expect(
      File('lib/common_display/common_display.dart').readAsStringSync(),
      isNot(contains('"San Bernadino, CA"')),
    );
  });

  test('Portuguese display repairs legacy UTF-8 mojibake in saved names', () {
    expect(
      localizedCreatureNameValue('RenÃ©e Gelbart', 'Civilian'),
      'Renée Gelbart',
    );
    expect(localizedCreatureNameValue('PrisÃ£o Ness', 'Prison'), 'Prisão Ness');
    expect(
      localizedCreatureNameValue('PÂNICO DAS DROGAS', 'Civilian'),
      'PÂNICO DAS DROGAS',
    );
  });

  test(
    'Portuguese translations preserve every source placeholder occurrence',
    () {
      for (final entry in englishCatalog.entries) {
        expect(
          _placeholderCounts(catalog[entry.key] ?? ''),
          _placeholderCounts(entry.value),
          reason: 'Placeholder mismatch for ${entry.key}',
        );
      }
    },
  );

  test('ballot measure labels use Portuguese noun order', () {
    for (final key in [
      'AZ Amendment {number}',
      'AR Amendment {number}',
      'CO Proposition {number}',
      'ID Amendment {number}',
      'ME Question {number}',
      'MA Question {number}',
      'MI Proposal {number}',
      'MO Amendment {number}',
      'MT Amendment {number}',
      'NV Question {number}',
      'OK Question {number}',
      'OR Measure {number}',
      'SD Measure {number}',
      'ND Measure {number}',
      'UT Amendment {number}',
      'WY Amendment {number}',
      'AK Measure {number}',
      'CA Proposition {number}',
      'NE Initiative {number}',
      'WA Initiative {number}',
    ]) {
      expect(
        catalog[key],
        isNot(
          matches(
            RegExp(r'^[A-Z]{2} (Emenda|Questão|Proposta|Medida|Proposição)'),
          ),
        ),
      );
    }
  });

  test('context-sensitive UI phrases are idiomatic Brazilian Portuguese', () {
    expect(
      catalog['{squad} has arrived at {site}.'],
      '{squad} chegou ao destino: {site}.',
    );
    expect(catalog['UW Medical'], 'Hospital UW');
    expect(
      catalog['F - Go in and fix up Conservative wounds'],
      'F - Entrar e tratar os ferimentos dos Conservadores',
    );
    expect(catalog['SWAT Officer'], 'Policial da SWAT');
    expect(
      catalog['A bank teller is available.'],
      'Há um caixa do banco disponível.',
    );
    expect(
      catalog['{name} looks at the Squad suspiciously.'],
      '{name} olha para o Esquadrão com suspeita.',
    );
    expect(catalog['month'], 'mês');
    expect(catalog['months'], 'meses');
    expect(catalog['House: {summary}'], 'Câmara: {summary}');
    expect(
      catalog['Net Change This Month (Day):'],
      'Variação líquida neste mês (dia):',
    );
    expect(
      catalog['stealing from Corporations.  I know they\'re hiding the truth.'],
      'roubando das Corporações.  Eu sei que eles estão escondendo a verdade.',
    );
    expect(
      catalog['killed {count} and wounded dozens more'],
      'matado {count} e ferido dezenas de outras pessoas',
    );
    expect(
      catalog['{approval}% have a favorable opinion of '],
      '{approval}% têm uma opinião favorável sobre o ',
    );
    expect(
      catalog['Elections are run fairly, though they remain heavily influenced by big money.'],
      'As eleições são justas, mas sofrem forte influência das grandes fortunas.',
    );
    expect(
      catalog['Semi-automatic versions of military rifles are widely available.'],
      'Versões semiautomáticas de rifles militares estão amplamente disponíveis.',
    );
    expect(catalog['The show was all right.'], 'O espetáculo foi razoável.');
    expect(
      catalog['The death penalty is permitted but only rarely applied.'],
      'A pena de morte é permitida, mas raramente aplicada.',
    );
    expect(
      catalog['are terrified of nuclear power'],
      'estão aterrorizados com a energia nuclear',
    );
    expect(
      catalog['I learned what it took to survive.  When to move on, where to hide.'],
      'Eu aprendi o que era preciso para sobreviver: quando seguir em frente e onde me esconder.',
    );
    expect(catalog['United States Flag'], 'Bandeira dos Estados Unidos');
    expect(catalog['Rainbow Pride Flag'], 'Bandeira do Orgulho LGBTQ+');
    expect(catalog['Transgender Pride Flag'], 'Bandeira do Orgulho Trans');
    expect(catalog['Transgender'], 'Transgênero');
    expect(catalog['Digital Terrorism'], 'Terrorismo digital');
    expect(catalog['Digital Vandalism'], 'Vandalismo digital');
    expect(
      catalog['the government torture and abuse human beings on our behalf.'],
      'o governo torture e abuse de seres humanos em nosso nome.',
    );
    expect(catalog['Feminist Flag'], 'Bandeira Feminista');
    expect(
      catalog['Capable medics will always provide'],
      'Médicos capacitados sempre oferecem',
    );
    expect(
      catalog['medical care to themselves or others'],
      'cuidados médicos para si ou para outros',
    );
    expect(
      catalog['in the same location.  This does not'],
      'no mesmo local. Isso não',
    );
    expect(catalog['Revolutionary'], 'Revolucionário');
    expect(catalog['Pan-African Flag'], 'Bandeira Pan-Africana');
    expect(
      catalog['Demonstrate your patriotism by flying the national flag.'],
      'Demonstre seu patriotismo hasteando a bandeira nacional.',
    );
    expect(
      catalog['{name} is still on your tail!'],
      '{name} ainda está no seu encalço!',
    );
    expect(
      catalog['{name} is moved to the courthouse for trial.'],
      '{name} segue para o tribunal para julgamento.',
    );
    expect(
      catalog['The trial proceeds.  Jury selection is first.'],
      'O julgamento prossegue.  A seleção do júri é a primeira etapa.',
    );
    expect(catalog['{name} is standing trial.'], '{name} está em julgamento.');
    expect(
      catalog['{name} was acquitted but returns to prison to serve time.'],
      'A Justiça absolveu {name}, mas retorna à prisão para cumprir pena.',
    );
    expect(
      catalog['and I went to live with my dad.  I learned gun safety the hard way.'],
      'e fui morar com meu pai. Aprendi do jeito difícil a ter cuidado com armas.',
    );
    expect(catalog['decriminalizing'], 'a descriminalização de ');
    expect(catalog['legalizing'], 'a legalização de ');
    expect(catalog['subsidizing'], 'o subsídio de ');
    expect(
      catalog['Fortify the compound for a siege'],
      'Fortificar o complexo para um cerco',
    );
    expect(
      catalog['{approval}% have a favorable opinion of '],
      '{approval}% têm uma opinião favorável sobre o ',
    );
    expect(
      catalog['You are not under siege... yet.'],
      'Você ainda não está sob cerco...',
    );
    expect(
      catalog['reduced stress and anxiety'],
      'uma redução do estresse e da ansiedade',
    );
    expect(
      catalog['learned to communicate with plants'],
      contains('aprenderam'),
    );
    expect(
      catalog['Generated think-tank name: {first} {second} {third}{preposition}'],
      '{third} {first}{preposition}{second}',
    );
    expect(catalog['NO LOVE LOST'], 'INIMIZADE DECLARADA');
    expect(
      catalog['{member} acted with {squad} instead of recruiting.'],
      '{member} agiu com {squad} em vez de recrutar.',
    );
    expect(
      catalog['{member} acted with {squad} instead of carrying out the planned activity.'],
      '{member} agiu com {squad} em vez de cumprir a atividade planejada.',
    );
    expect(catalog['LIGHTS OUT'], 'LUZES APAGADAS');
    expect(catalog['No ammo required!'], 'Não requer munição!');
    expect(
      catalog['AM RADIO PROPAGANDA EXPOSED'],
      'PROPAGANDA DE RÁDIO AM EXPOSTA',
    );
    expect(
      catalog['Defund Healthcare Programs'],
      'Cortar o Financiamento de Programas de Saúde',
    );
    expect(
      catalog['Drug Addiction Treatment'],
      'Tratamento da Dependência Química',
    );
    expect(catalog['ER visit'], 'Visita ao Pronto-Socorro');
    expect(catalog['Protect LGBTQ+ Rights'], 'Proteger os Direitos LGBTQ+');
    expect(catalog['DNA'], 'DNA');
    expect(
      catalog["Couldn't organize a piss-up in a brewery"],
      'Não conseguiria organizar nem uma festa numa cervejaria.',
    );
    expect(
      catalog["Wouldn't trust 'em to run a bath"],
      'Não confiaria neles nem para preparar um banho.',
    );
    expect(
      catalog['I have some sweet pens we can sign the paperwork with, and we '],
      'Tenho umas canetas bacanas com as quais podemos assinar a papelada, e ',
    );
    expect(catalog['DEO VINDICE'], 'DEO VINDICE');
    expect(
      catalog['A - Spend a hundred bucks to take {firstName} out on the town.'],
      'A - Gastar cem dólares para sair com {firstName}.',
    );
    expect(catalog["You're in for it now!"], 'Você está encrencado agora!');
    expect(catalog['PUNDITS DOWN'], 'COMENTARISTAS DERRUBADOS');
    expect(
      catalog['Rent stabilization laws and subsidies are in place to keep housing affordable.'],
      'Existem leis de estabilização de aluguéis e subsídios para manter a habitação acessível.',
    );
    expect(
      catalog['a busy downtown intersection'],
      'um cruzamento movimentado no centro',
    );
    expect(
      catalog['"A human after my own heart, in more ways than one."'],
      '"Uma pessoa feita à minha medida, de várias maneiras."',
    );
    expect(catalog['{name1} {versus} {name2}'], '{name1} {versus} {name2}');
    expect(
      catalog['Preview — arrow keys move, Esc exits · Floor '],
      'Prévia — use as setas para mover, Esc para sair · Andar ',
    );
    expect(
      catalog['The pursuing headlights flash in your mirrors.'],
      'Os faróis dos carros que perseguem você piscam nos seus retrovisores.',
    );
    expect(
      catalog['is forced into a headlock!'],
      'é imobilizado com uma chave de cabeça!',
    );
    expect(
      catalog['media, the Conservative masses are pouring into {district} '],
      'sociais, as massas conservadoras invadem {district} ',
    );
    expect(
      catalog['speaks into a loudspeaker: "Liberal Crime Squad! We\'re here '],
      'fala em um alto-falante: "Esquadrão do Crime Liberal! Estamos aqui.',
    );
    expect(catalog['"Huh?" <looks dumbfounded>'], '"Hã?" <parece estupefato>');
    expect(catalog['engaged in '], 'se envolveu em ');
    expect(
      catalog['gun ownership would help to bring violence like this to '],
      'o aumento da posse de armas ajudaria a pôr fim a uma violência como esta ',
    );
    expect(catalog['an end.&r'], 'de vez.&r');
    expect(
      catalog['A gang of heavily armed vigilantes calling themselves the Conservative Crime Squad went on a suicidal rampage yesterday, according to a spokesperson from the police department.&r'],
      contains('iniciou ontem uma onda de violência suicida'),
    );
    expect(
      catalog.values.where((value) => value.contains('se autodenominam')),
      isEmpty,
    );
    expect(catalog['A fruit seller is squashed!'], contains('esmagado'));
    expect(
      catalog['do not trust Conservative Cable News'],
      'não confiam nas notícias conservadoras da TV a cabo',
    );
    expect(
      catalog['The sooner we can move to a single payer system, the better.'],
      contains('sistema de saúde'),
    );
    expect(
      catalog['The power of the Arch Conservative far right is growing...'],
      'O poder da extrema-direita Arqui Conservadora está crescendo...',
    );
    expect(
      catalog['But the Arch Conservative far right also gained seats.'],
      'Mas a extrema-direita Arqui Conservadora também ganhou assentos.',
    );
    expect(
      catalog['But the Arch Conservative far right still gained seats.'],
      'Mas a extrema-direita Arqui Conservadora ainda conquistou assentos.',
    );
  });

  test('founder biography bonuses keep Portuguese punctuation and date casing', () {
    const expected = {
      '+2 Agility, June 30th': '+2 Agilidade, 30 de junho',
      '+2 Strength, September 5th': '+2 Força, 5 de setembro',
      '+2 Intelligence, November 9th': '+2 Inteligência, 9 de novembro',
      '+2 Charisma, October 8th': '+2 Carisma, 8 de outubro',
      '+2 Heart, May 17th': '+2 Coração, 17 de maio',
      '+1 Computers, +1 Intelligence': '+1 Computadores, +1 Inteligência',
      '+3 Computers': '+3 Computadores',
      '+4 Int, +2 Science Computers Writing and Teaching, +1 Business and Law':
          '+4 Int., +2 Ciência, Computadores, Escrita e Ensino, +1 Negócios e Lei',
      '+4 Heart, +1 Intelligence Strength Agility and Charisma':
          '+4 Coração, +1 Inteligência, Força, Agilidade e Carisma',
      'Trains: Computers, Security, Stealth, Disguise, Tailoring, Seduction,':
          'Treina: Computadores, Segurança, Furtividade, Disfarce, Alfaiataria, Sedução,',
      'I resorted to controlling people.  I built my own clique of outcasts.':
          'Passei a manipular pessoas. Construí meu próprio grupo de marginalizados.',
      'my step mom shot her ex-husband, my dad, with a shotgun.  She got off.':
          'Minha madrasta atirou no ex-marido dela, meu pai, com uma espingarda. Ela foi absolvida.',
    };
    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
  });

  test('management data vocabulary is localized', () {
    for (final entry in {
      'Beige': 'Bege',
      'Black': 'Preto',
      'Red': 'Vermelho',
      'White': 'Branco',
      'Pawnshop': 'Casa de Penhores',
      '1 Daily Ration': '1 Ração diária',
      '1 day of Food Left.': '1 dia de comida restante.',
      '{days} days of Food Left.': '{days} dias de comida restante.',
      '{rations} Daily Rations': '{rations} Rações diárias',
      'treason': 'traição',
      'illegal entry into the United States':
          'entrada ilegal nos Estados Unidos',
    }.entries) {
      expect(LcsI18n.tr(entry.key), entry.value);
    }
  });

  test('agenda polling fragments preserve Portuguese articles', () {
    expect(
      catalog['{approval}% have a favorable opinion of '],
      '{approval}% têm uma opinião favorável sobre o ',
    );
    expect(
      catalog['are concerned about gun violence'],
      'estão preocupados com a violência armada',
    );
    expect(catalog['animal research'], 'Pesquisa com animais');
    expect(
      catalog['internal animal research reports'],
      'Relatórios internos de pesquisa com animais',
    );
    expect(
      catalog['deplore animal research'],
      'deploram a pesquisa com animais',
    );
  });

  test('site destination names are translated in Portuguese', () {
    expect(catalog['Police Station'], 'Delegacia de Polícia');
    expect(catalog['Courthouse'], 'Fórum');
    expect(catalog['First American Bank'], 'Primeiro Banco Americano');
    expect(catalog['AM Radio Station'], 'Estação de Rádio AM');
    expect(catalog['Health Insurance HQ'], 'Sede do Seguro Saúde');
  });

  test('bank vault continuation fragments stay translated and contextual', () {
    const expected = {
      'The vault door has three layers: A combo lock, ':
          'A porta do cofre tem três camadas: Uma fechadura de combinação, ',
      'an electronic lock, and a biometric lock.':
          'uma fechadura eletrônica e uma fechadura biométrica.',
      'The squad will need a security expert, a computer ':
          'A equipe precisará de um especialista em segurança, um especialista em informática ',
      'expert, and one of the bank managers.': 'e um dos gerentes do banco.',
      'Open the bank vault? (Yes or No)':
          'Abrir o cofre do banco? (Sim ou Não)',
      'but you\'ll still have to crack the other locks.':
          'mas você ainda terá de abrir as outras fechaduras.',
      'be cracked by a security expert.':
          'ser aberta por um especialista em segurança.',
      'on the other side of this door...': 'do outro lado desta porta...',
      'be bypassed by a computer expert.':
          'ser contornada por um especialista em informática.',
      'The money was so close the squad could taste it!':
          'O dinheiro estava tão perto que o esquadrão quase podia sentir seu gosto!',
      'to the bank\'s managers.': 'aos gerentes do banco.',
      'The hostage is forced to open the vault.':
          'O refém é forçado a abrir o cofre.',
      'and will join the active LCS to avoid arrest.':
          'e se juntará ao LCS ativo para evitar a prisão.',
      'The squad has nobody that can do the job.':
          'O esquadrão não tem ninguém capaz de fazer o trabalho.',
      'The teller window is empty.': 'A janela do caixa está vazia.',
    };

    for (final entry in expected.entries) {
      expect(englishCatalog[entry.key], entry.key, reason: entry.key);
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
    expect(
      catalog['The squad will need a security expert, a computer '],
      isNot(contains('um computador ')),
    );
  });

  test('playtest save, score, and crash copy stays compact and consistent', () {
    expect(catalog['Error - Crash Expected'], 'Erro - Falha esperada');
    expect(
      catalog['Manage Conservatively Broken Saved Game'],
      'Gerenciar Salvamento Corrompido com Cautela',
    );
    expect(catalog['Flags Bought: {count}'], 'Bandeiras compr.: {count}');
    expect(catalog['Flags Burned: {count}'], 'Bandeiras queim.: {count}');
    expect(catalog[r'$ Spent: {count}'], r'Gastos: {count}');
    expect(catalog[r'$ Taxed: {count}'], r'Impostos: {count}');
    expect(
      catalog['Fastest Victory: {month} {year}'],
      'Vitória mais rápida: {month}/{year}',
    );
    expect(
      catalog['Are you SURE you want to delete this saved game?'],
      'Tem CERTEZA de que quer excluir este salvamento?',
    );
  });

  test('playtest combat and kidnapping fragments stay localized', () {
    expect(
      catalog["{name}'s tongue is blown off!"],
      'A língua de {name} foi arrancada!',
    );
    expect(catalog['{name} is arrested.'], 'A polícia deteve {name}.');
    expect(
      catalog['{properName}, aka {name}, is arrested.'],
      'As autoridades prendem {properName}, vulgo {name}.',
    );
    expect(
      LcsI18n.processString('{properName}, aka {name}, is arrested.', {
        'properName': 'Sergio Macy',
        'name': localizedCreatureNameValue('Police Officer', 'Agent'),
      }),
      'As autoridades prendem Sergio Macy, vulgo Oficial de Polícia.',
    );
    expect(
      catalog['{name} is taken into custody and rehabilitated.'],
      'As autoridades colocam {name} sob custódia para reabilitação.',
    );
    expect(
      LcsI18n.processString('{name} is taken into custody and rehabilitated.', {
        'name': localizedCreatureNameValue('Police Officer', 'Agent'),
      }),
      'As autoridades colocam Oficial de Polícia sob custódia para reabilitação.',
    );
    expect(catalog['{name} has been rescued.'], 'Conseguiram resgatar {name}.');
    expect(
      LcsI18n.processString('{name} has been rescued.', {
        'name': localizedCreatureNameValue('Police Officer', 'Police Officer'),
      }),
      'Conseguiram resgatar Oficial de Polícia.',
    );
    expect(
      catalog['The cops have raided the {location}, an unoccupied safehouse.'],
      'Os policiais invadiram o local chamado {location}, um esconderijo vazio.',
    );
    expect(
      LcsI18n.processString(
        'The cops have raided the {location}, an unoccupied safehouse.',
        {'location': 'Escola Velha'},
      ),
      'Os policiais invadiram o local chamado Escola Velha, um esconderijo vazio.',
    );
    expect(
      catalog['The cops have raided the {location}.  No LCS members were present.'],
      'A polícia fez uma batida no local chamado {location}. Nenhum membro do LCS estava presente.',
    );
    expect(
      catalog['Conservatives have raided the {location}, an unoccupied safehouse.'],
      'Conservadores invadiram o local chamado {location}, um esconderijo vazio.',
    );
    final medicalReceiptLabels = {
      'Total outstanding debt': 'Total da dívida pendente',
      'Cash paid': 'Valor pago',
      'Good faith adjustment': 'Ajuste de boa-fé',
      'Total debt cleared': 'Total da dívida quitada',
      'Total debt remaining': 'Dívida restante',
    };
    for (final entry in medicalReceiptLabels.entries) {
      expect(catalog[entry.key], entry.value);
      expect(LcsI18n.tr(entry.key), entry.value);
      expect(entry.value.length, lessThanOrEqualTo(28));
    }
    expect(catalog['Club Security'], 'Segurança de Boate');
    expect(catalog['Naked'], 'Nu');
    expect(catalog['flails at'], 'golpeia');
    expect(catalog["{name}'s {armor}"], '{armor} de {name}');
    expect(catalog['Overalls'], 'Macacão');
    expect(catalog['Police Uniform'], 'Uniforme Policial');
    expect(catalog['Police Gang Unit'], 'Unidade Policial');
    expect(catalog['Security Guard'], 'Segurança');
    expect(
      localizedCreatureNameValue('Security Guard', 'Security Guard'),
      'Segurança',
    );
    expect(LcsI18n.hasTranslation('Police Gang Unit'), isTrue);
    expect(
      localizedCreatureNameValue('Police Gang Unit', 'Different type name'),
      'Unidade Policial',
    );
    expect(
      localizedCreatureNameValue('SWAT Officer', 'SWAT Officer'),
      'Policial da SWAT',
    );
    expect(
      localizedCreatureNameValue('College Student', 'College Student'),
      'Estudante Universitário',
    );
    expect(catalog['Private Military'], 'Militar Privado');
    expect(LcsI18n.hasTranslation('Private Military'), isTrue);
    expect(
      localizedCreatureNameValue('Private Military', 'Private Military'),
      'Militar Privado',
    );
    expect(catalog['Guard Dog'], 'Cão de Guarda');
    expect(LcsI18n.hasTranslation('Guard Dog'), isTrue);
    expect(
      localizedCreatureNameValue('Guard Dog', 'Guard Dog'),
      'Cão de Guarda',
    );
    expect(catalog['Actuary'], 'Atuário');
    expect(catalog['Claims Adjuster'], 'Regulador de Sinistros');
    expect(catalog['Auditor'], 'Auditor');
    expect(catalog['CPA'], 'CPA');
    expect(
      localizedCreatureNameValue('Claims Adjuster', 'Claims Adjuster'),
      'Regulador de Sinistros',
    );
    expect(localizedCreatureNameValue('actuary', 'Actuary'), 'Atuário');
    expect(localizedCreatureNameValue('CPA', 'CPA'), 'CPA');
    expect(catalog['responds'], 'responde');
    expect(catalog['openly stares'], 'encara abertamente');
    expect(
      catalog['eyeing the Liberals with suspicion.'],
      'encarando os Liberais com desconfiança.',
    );
    expect(
      catalog['but {target2} writhes away!'],
      'mas {target2} se contorce e escapa!',
    );
    expect(catalog['he'], 'ele');
    expect(catalog['she'], 'ela');
    expect(
      catalog['You are about to exit the compound to lift the Conservative'],
      'Você está prestes a sair do complexo para acabar com o',
    );
    expect(
      catalog['+2 Martial Arts, +1 Strength, Katana and Wakizashi'],
      '+2 Artes Marciais, +1 Força, Katana e Wakizashi',
    );
  });

  test('fleeing Portuguese creature names preserve acronym casing', () {
    expect(lowercaseFirstCharacter('Policial da SWAT'), 'policial da SWAT');
    expect(lowercaseFirstCharacter('CPA'), 'CPA');
    expect(lowercaseFirstCharacter(''), isEmpty);
  });

  test(
    'Portuguese combat heart injuries contract articles for role labels',
    () {
      final swatOfficer = Creature.fromId(CreatureTypeIds.swat)
        ..name = 'SWAT Officer'
        ..gender = Gender.male;
      final namedTarget = Creature.fromId(CreatureTypeIds.swat)
        ..name = 'Zack Marsh'
        ..gender = Gender.male;

      expect(
        LcsI18n.processString("{name}'s heart is blasted!", {
          'name': localizedCreaturePossessiveName(swatOfficer),
        }),
        'O coração do Policial da SWAT foi destruído!',
      );
      expect(
        LcsI18n.processString("{name}'s heart is blasted!", {
          'name': localizedCreaturePossessiveName(namedTarget),
        }),
        'O coração de Zack Marsh foi destruído!',
      );
    },
  );

  test('standalone combat injuries use natural Portuguese past tense', () {
    final injuryTranslations = {
      "{name}'s right lung is punctured!":
          'O pulmão direito de {name} foi perfurado!',
      "{name}'s tongue is torn out!": 'A língua de {name} foi arrancada!',
      "{name}'s left lung is blasted!":
          'O pulmão esquerdo de {name} foi destruído!',
      "{name}'s spleen is torn!": 'O baço de {name} foi rasgado!',
      "{name}'s tongue is burned away!": 'A língua de {name} foi queimada!',
      "{name}'s left lung is punctured!":
          'O pulmão esquerdo de {name} foi perfurado!',
      "{name}'s stomach is torn!": 'O estômago de {name} foi rasgado!',
      "{name}'s liver is torn!": 'O fígado de {name} foi rasgado!',
      "{name}'s right kidney is blasted!":
          'O rim direito de {name} foi destruído!',
      "{name}'s face is removed!": 'O rosto de {name} foi removido!',
      "{name}'s lower spine is broken!":
          'A coluna inferior de {name} foi quebrada!',
      "{name}'s spleen is punctured!": 'O baço de {name} foi perfurado!',
      "{name}'s left eye is removed!":
          'O olho esquerdo de {name} foi removido!',
      "{name}'s face is torn off!": 'O rosto de {name} foi arrancado!',
      "{name}'s right eye is removed!":
          'O olho direito de {name} foi removido!',
      "{name}'s neck is broken!": 'O pescoço de {name} foi quebrado!',
      "{name}'s face is cut away!": 'O rosto de {name} foi cortado!',
      "{name}'s right eye is shot out!":
          'O olho direito de {name} foi alvejado!',
      "{name}'s right kidney is torn!": 'O rim direito de {name} foi rasgado!',
      "{name}'s nose is cut off!": 'O nariz de {name} foi cortado!',
      "{name}'s face is blasted off!": 'O rosto de {name} foi destruído!',
      "{name}'s heart is torn!": 'O coração {name} foi rasgado!',
      "{name}'s nose is removed!": 'O nariz de {name} foi removido!',
      "{name}'s right lung is blasted!":
          'O pulmão direito de {name} foi destruído!',
      "{name}'s upper spine is shattered!":
          'A coluna superior de {name} foi estilhaçada!',
      "{name}'s neck bones are shattered!":
          'Os ossos do pescoço de {name} foram estilhaçados!',
      "{name}'s nose is blown off!": 'O nariz de {name} foi destruído!',
      "{name}'s liver is blasted!": 'O fígado de {name} foi destruído!',
      "{name}'s nose is torn off!": 'O nariz de {name} foi arrancado!',
      "{name}'s stomach is blasted!": 'O estômago de {name} foi destruído!',
      "{name}'s right lung is torn!": 'O pulmão direito de {name} foi rasgado!',
      "{name}'s stomach is punctured!": 'O estômago de {name} foi perfurado!',
      "{name}'s left lung is torn!": 'O pulmão esquerdo de {name} foi rasgado!',
      "{name}'s lower spine is shattered!":
          'A coluna inferior de {name} foi estilhaçada!',
      "{name}'s upper spine is broken!":
          'A coluna superior de {name} foi quebrada!',
    };

    for (final entry in injuryTranslations.entries) {
      expect(catalog[entry.key], entry.value);
    }
  });

  test('plural tooth injuries use complete Portuguese templates', () {
    expect(
      catalog["All {teethminus} of {name}'s teeth are shot out!"],
      'Todos os {teethminus} dentes de {name} foram arrancados!',
    );
    expect(
      catalog["{teethminus} of {name}'s teeth are burned away!"],
      '{teethminus} dentes de {name} foram queimados!',
    );
    expect(
      catalog["All {teethminus} of {name}'s teeth are knocked out!"],
      'Todos os {teethminus} dentes de {name} foram derrubados!',
    );
  });

  test('headline translations preserve Portuguese accents and context', () {
    const expected = {
      'ARMY ROLLS OUT': 'EXÉRCITO TOMA AS RUAS',
      'DIRTY COP': 'POLICIAL SUJO',
      'CLINIC MURDER': 'ASSASSINATO NA CLÍNICA',
      'FBI HUNTS CCS': 'FBI CAÇA A CCS',
      'INTELLIGENCE FILES LEAKED': 'ARQUIVOS DE INTELIGÊNCIA VAZADOS',
      'UNDER SIEGE: ESCAPE OR ENGAGE': 'CERCO: FUGIR OU ENFRENTAR',
      'HATE RALLY': 'COMÍCIO DE ÓDIO',
      'NEWS ANCHOR': 'ÂNCORA DE TV',
      'AM IMPLOSION': 'IMPLOSÃO AM',
      'TAX EVASION': 'EVASÃO FISCAL',
      'CRIME OF HATE': 'CRIME DE ÓDIO',
      'SPARK OF HOPE': 'FAÍSCA DE ESPERANÇA',
      'WOKE HIRE': 'CONTRATAÇÃO WOKE',
      'LIBERAL WIN': 'VITÓRIA LIBERAL',
      'HEROES RISE': 'HERÓIS SURGEM',
      'TRAGIC END': 'FIM TRÁGICO',
      'DRUG PANIC': 'PÂNICO DAS DROGAS',
      'WHAT THE LOVE': 'QUE AMOR É ESSE',
      'DODGED BULLET': 'ESCAPOU POR POUCO',
      'NHS CRISIS': 'CRISE DO NHS',
      'APE EXPLORERS': 'EXPERIMENTOS COM MACACOS',
      'DRUG STUDY': 'ESTUDO SOBRE DROGAS',
      'GM FOOD FAIRE': 'FEIRA DE ALIMENTOS GM',
      'FINALLY GONE': 'FINALMENTE CAPTURADO',
      'RAIDS END CCS': 'RAIDES ACABAM COM A CCS',
      'RELEASING PRISONERS': 'LIBERTAÇÃO DE PRESOS',
      'INTERVIEW: LCS UNDER SIEGE': 'ENTREVISTA: LCS SOB CERCO',
      'LAB CRUELTY': 'CRUELDADE NO LABORATÓRIO',
      'DYING DENIAL': 'NEGATIVA FATAL',
      'LAVISH LIES': 'MENTIRAS EXTRAVAGANTES',
    };
    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
    expect(catalog['LCS FIGHTS'], 'LCS LUTA');
  });

  test('recent context audit fixes agreement and idiomatic phrasing', () {
    expect(
      catalog['All manner of military weapons can be bought and sold freely.'],
      'Todas as armas militares podem ser compradas e vendidas livremente.',
    );
    expect(
      catalog['Immigration is illegal, and noncitizens are shipped to Mexico at gunpoint.'],
      'A imigração é ilegal, e não cidadãos são enviados para o México sob a mira de uma arma.',
    );
    expect(
      catalog['The other power community service has is that it can forge civilians '],
      'Outra vantagem do serviço comunitário é transformar civis ',
    );
    expect(
      catalog['│   in Los Angeles.  The entire thing is caught on  │'],
      '│   em Los Angeles.  Tudo é filmado  │',
    );
  });

  test('new-game opening fragments compose into grammatical Portuguese', () {
    final opening = [
      'Following a series of violent protests from the far right, Conservative',
      'President {name} has resigned in disgrace.  His hardcore',
      'Arch-Conservative Vice President, {name}, a close ally of the',
      'rioters, has been sworn in as the new President of the United States.',
    ].map((key) => catalog[key]).join(' ');

    expect(
      opening,
      'Após uma série de protestos violentos da extrema-direita, o '
      'presidente Conservador {name} renunciou em desgraça. Seu '
      'vice-presidente arqui-conservador, {name}, aliado próximo dos '
      'manifestantes, foi empossado como novo Presidente dos Estados Unidos.',
    );

    const openingKey =
        'Following a series of violent protests from the far right, '
        'Conservative President {oldPresident} has resigned in disgrace. '
        'His hardcore Arch-Conservative Vice President, {president}, a close '
        'ally of the rioters, has been sworn in as the new President of the '
        'United States.';
    expect(
      catalog[openingKey],
      'Após uma série de protestos violentos da extrema-direita, o presidente '
      'Conservador {oldPresident} renunciou em desgraça. Seu vice-presidente '
      'de extrema-direita Arqui Conservadora, {president}, aliado próximo dos '
      'manifestantes, foi empossado como novo Presidente dos Estados Unidos.',
    );
  });

  test(
    'generated names and contextual labels avoid translator annotations',
    () {
      expect(catalog['Guatemala'], 'Guatemala');
      expect(catalog['Honduras'], 'Honduras');
      expect(catalog['Haiti'], 'Haiti');
      expect(catalog['El Salvador'], 'El Salvador');
      expect(catalog['Natural'], 'Natural');
      expect(catalog['Primal'], 'Primitivo');
      expect(catalog['Inquirer'], 'Inquirer');
      expect(catalog['Fort'], 'Forte');
      expect(catalog['Fore'], 'Fore');
      expect(catalog['Mega'], 'Mega');
      expect(catalog['Franken'], 'Franken');
      expect(catalog['Donald J. Trump'], 'Donald J. Trump');
      expect(catalog['National Mall'], 'National Mall');
      expect(catalog['Venezuela'], 'Venezuela');
      expect(catalog['Ply'], 'Ply');
      expect(catalog['Rio'], 'Rio');
      expect(catalog['United'], 'Unido');
      expect(catalog['Wizard'], 'Mago');
      expect(catalog['Fandango'], 'Fandango');
      expect(catalog['Thing'], 'Coisa');
      expect(catalog['Secret'], 'Secreto');
      expect(catalog['Star'], 'Estrela');
      expect(catalog['Friend'], 'Amigo');
      expect(catalog['Inter'], 'Inter');
      expect(catalog['Uni'], 'Uni');
      expect(catalog['Inc.'], 'Inc.');
      expect(catalog['L.L.C.'], 'L.L.C.');
      expect(catalog['Dis'], 'Dis');
      expect(catalog['Hill'], 'Colina');
      expect(catalog['MBC'], 'MBC');
      expect(catalog['MedStar Washington'], 'MedStar Washington');
    },
  );

  test('event and selection labels preserve their intended context', () {
    expect(catalog['Black And Proud Day'], 'Dia do Orgulho Negro');
    expect(catalog["I'm A Liberal Day"], 'Dia de Ser Liberal');
    expect(catalog['Adopt-A-Conservative Day'], 'Dia de Adotar um Conservador');
    expect(
      catalog['Choose a Liberal squad member to SPEND.'],
      'Escolha um membro Liberal do esquadrão para PAGAR.',
    );
    expect(
      catalog['"Trans men are men, {comment}. Get out."'],
      '"Homens trans são homens, {comment}. Cai fora."',
    );
    expect(catalog['You some kinda queer?'], 'Você é algum tipo de viado?');
    expect(
      catalog['a deserted transit station'],
      'uma estação de transporte público abandonada',
    );
    expect(
      catalog['The Liberal Crime Squad was in permanent hiding in {month} {year}.'],
      'O Esquadrão do Crime Liberal ficou permanentemente escondido em {month} de {year}.',
    );
    expect(
      catalog['The LCS has &G{funds}&w available.'],
      'O LCS tem &G{funds}&w disponíveis.',
    );
    expect(
      catalog['Taking Undercover Action:   What will {name} focus on?'],
      'Ação Encoberta:   Qual será o foco de {name}?',
    );
    expect(
      catalog['Press a letter to specify passengers for that Liberal vehicle.'],
      'Pressione uma letra para escolher os passageiros daquele veículo Liberal.',
    );
    expect(
      catalog['available.  If you have a larger pool of Liberals, they'],
      'disponível. Se você tiver uma reserva maior de Liberais, eles',
    );
  });

  test('title-screen copy preserves names and uses idiomatic sentence case', () {
    expect(
      catalog['Bay 12 Games, IsaacG, SlatersQuest, TheCheshireCat, Kamal-Sadek,'],
      'Bay 12 Games, IsaacG, SlatersQuest, TheCheshireCat, Kamal-Sadek,',
    );
    expect(
      catalog['Select an Option to Pursue your Liberal Agenda'],
      'Selecione uma opção para seguir sua agenda liberal',
    );
    expect(catalog['Let Me Choose'], 'Deixe-me escolher');
    expect(catalog['Let Fate Decide'], 'O destino decide');
    expect(
      catalog['In the moments after I was born in 2004...'],
      'Pouco depois de eu nascer, em 2004...',
    );
    expect(
      catalog['What is your name to the people?'],
      'Como você será conhecido pelo povo?',
    );
  });

  test('generated commerce names use phrase-level Portuguese templates', () {
    expect(catalog['{name} Pawn & Gun'], '{name} — Casa de penhores e armas');
    expect(
      catalog['{adjective} {noun} Insurance'],
      'Seguros {noun} {adjective}',
    );
    expect(
      catalog['{adjective} {noun} Latte Stand'],
      'Quiosque de Latte {noun} de {adjective}',
    );
  });

  test('generated commerce names compose with Portuguese word order', () {
    expect(
      LcsI18n.processString('{name} Pawn & Gun', {'name': 'Towne'}),
      'Towne — Casa de penhores e armas',
    );
    expect(
      LcsI18n.processString('{adjective} {noun} Insurance', {
        'adjective': LcsI18n.tr('Human'),
        'noun': LcsI18n.tr('Care'),
      }),
      'Seguros Cuidado Humano',
    );
    expect(
      LcsI18n.processString('{adjective} {noun} Latte Stand', {
        'adjective': LcsI18n.tr('Caffeine'),
        'noun': LcsI18n.tr('Mug'),
      }),
      'Quiosque de Latte Caneca de Cafeína',
    );
    expect(
      LcsI18n.processString('{adjective} {noun} Latte Stand', {
        'adjective': LcsI18n.tr('Milky'),
        'noun': LcsI18n.tr('Mug'),
      }),
      'Quiosque de Latte Caneca de Leite',
    );
    expect(
      LcsI18n.processString('{adjective} {noun} Latte Stand', {
        'adjective': LcsI18n.tr('Frothy'),
        'noun': LcsI18n.tr('Mug'),
      }),
      'Quiosque de Latte Caneca de Espuma',
    );
  });

  test('audited phrases do not retain literal or non-Portuguese wording', () {
    expect(
      catalog['{letter} - Travel to a Different City'],
      '{letter} - Viajar para outra cidade',
    );
    expect(
      catalog['{name} charms the jury into not calling the guards, but fails '],
      contains('júri'),
    );
    expect(
      catalog['{name} knocks on people\'s doors, turned away every time.'],
      contains('rejeitado'),
    );
    expect(catalog['Legislative Agenda {year}'], 'Agenda Legislativa {year}');
    expect(
      catalog['{name} brandishes the {weapon}!'],
      '{name} empunha o {weapon}!',
    );
    expect(
      catalog['a video tour of the Chernobyl dead zone'],
      'um vídeo mostrando a zona morta de Chernobyl',
    );
    expect(catalog['cowers in the corner.'], 'Encolhe-se no canto.');
    expect(catalog['{name} {cower}'], '{name} {cower}');
    expect(catalog['{items}, {item}'], '{items}, {item}');
    expect(
      catalog['crawls off trailing blood...'],
      'Rasteja para longe, deixando um rastro de sangue...',
    );
    expect(
      catalog['issue with you, we\'re not gonna try to bring you to justice '],
      startsWith('político com você'),
    );
    expect(
      catalog['bypass the vault\'s electronic lock'],
      'contornar a fechadura eletrônica do cofre',
    );
  });

  test('possessive and object pronouns keep Portuguese word order', () {
    expect(catalog['{pronoun} cellphone'], 'o celular {pronoun}');
    expect(catalog['{pronoun} goldfish'], 'o peixinho dourado {pronoun}');
    expect(catalog['{pronoun} fursona'], 'a fursona {pronoun}');
    expect(catalog['{pronoun} anime waifu'], 'a waifu de anime {pronoun}');
    expect(
      catalog['{name} will be returned to prison to resume {pronoun} earlier sentence.'],
      '{name} retorna à prisão para continuar cumprindo a pena anterior {pronoun}.',
    );
    expect(
      LcsI18n.processString(
        '{name} will be returned to prison to resume {pronoun} earlier sentence.',
        {
          'name': 'Roberta Westlake',
          'pronoun': LcsI18n.translatePronoun(
            'her',
            role: PronounRole.possessive,
          ),
        },
      ),
      'Roberta Westlake retorna à prisão para continuar cumprindo a pena anterior dela.',
    );
    expect(
      catalog['The ransom money is lost in the chaos, but {lead} manages to escape with {possessive} life.'],
      contains('com a vida {possessive}'),
    );
    expect(
      catalog['{possessive} face was completely caved in'],
      'o rosto {possessive} fosse completamente esmagado',
    );
    expect(
      catalog['{possessive} arm was broken in multiple places'],
      'o braço {possessive} fosse quebrado em vários lugares',
    );
    expect(
      catalog['{subject} was paralyzed from the neck down'],
      '{subject} perdesse os movimentos do pescoço para baixo',
    );
    expect(
      catalog['{subject} was vomiting blood'],
      '{subject} vomitasse sangue',
    );
    expect(
      catalog['{subject} lost all of {possessive} teeth'],
      '{subject} perdeu todos os dentes {possessive}',
    );
    expect(
      catalog['everything {pronoun} feels guilty or ashamed of, '],
      'tudo pelo que {pronoun} sente culpa ou vergonha, ',
    );
    expect(
      catalog['if {pronoun} is interested in that sort of thing.'],
      'se {pronoun} tem interesse nesse tipo de coisa.',
    );
    expect(
      catalog['mutters "fuck yes" under {hisHer} breath.'],
      'murmura "caralho, sim" baixinho, no fôlego {hisHer}.',
    );
    expect(
      catalog['looks like {pronoun} might have changed {possessive} mind about some things.'],
      'parece que {pronoun} pode ter mudado o ponto de vista {possessive} sobre algumas coisas.',
    );
    expect(
      catalog['decolonizing {hostagePossessive} mind.'],
      'descolonizando a mente {hostagePossessive}.',
    );
    expect(
      catalog['plays a selection of protest songs on {leadPossessive} cell '],
      'toca uma seleção de músicas de protesto no celular {leadPossessive} ',
    );
    expect(
      catalog['get in touch with {hostagePossessive} true feelings.'],
      'entrar em contato com os verdadeiros sentimentos {hostagePossessive}.',
    );
    expect(
      catalog['gets away by the skin of {possessive} teeth'],
      'escapa por um triz, por pouco não perde os dentes {possessive}',
    );
    expect(
      catalog['{name} is beginning to see the error of {possessive} ways.'],
      '{name} está começando a perceber os próprios erros {possessive}.',
    );
    expect(
      catalog['brings in gardening supplies and teaches {hostage} how to grow {hostagePossessive} own '],
      'traz suprimentos de jardinagem e ensina {hostage} a cultivar a própria comida {hostagePossessive} ',
    );
    expect(
      catalog['unleashes {gender_his_her} Stand on'],
      'libera {gender_his_her} Stand contra',
    );
    expect(
      catalog['sacrificed the guard on a makeshift {religion} altar'],
      'sacrificado o guarda em um altar {religion} improvisado',
    );
    expect(
      catalog['{name} ODs on smuggled drugs, then breaks out of the medical ward!'],
      '{name} sofre uma overdose de drogas contrabandeadas e depois foge da enfermaria médica!',
    );
  });

  test('reviewed action translations preserve their gameplay context', () {
    expect(
      catalog["\"Dude... that's like... totally bumming me.\""],
      "\"Cara... isso está me deixando muito para baixo.\"",
    );
    expect(
      catalog["\"Hey, you wanna go rub one off?\""],
      "\"Ei, quer bater uma?\"",
    );
    expect(
      catalog["\"Absolutely not. Clean up a bit.\""],
      "\"De jeito nenhum. Dê uma limpada.\"",
    );
    expect(
      catalog["\"Fine.  Clear out your room.\""],
      "\"Tudo bem. Desocupe seu quarto.\"",
    );
    expect(
      catalog["\"Can't come through here, youngster.\""],
      "\"Você não pode passar por aqui, jovem.\"",
    );
    expect(
      catalog["\"Not after I do this.\" <shits pants>"],
      "\"Não depois que eu fizer isto.\" <caga nas calças>",
    );
    expect(
      catalog["\"Non-targets please leave the site.\""],
      "\"Pessoas que não são alvos, por favor, saiam do local.\"",
    );
    expect(
      catalog["\"Stand still so I can pick you up!\""],
      "\"Fique parado para eu poder te cantar!\"",
    );
    expect(catalog['at the Shopping Mall'], 'no shopping center');
    expect(catalog['blood draining'], 'drenagem de sangue');
    expect(
      catalog['being fed into a meat processing plant'],
      'ser enviados para uma fábrica de processamento de carne',
    );
    expect(
      catalog['hundreds of Liberal elites were supposedly generating forgeries, '],
      'centenas de elites Liberais supostamente estavam gerando falsificações, ',
    );
    expect(
      catalog['Your traps will harass the enemy, but not the Squad.'],
      'Suas armadilhas vão atormentar o inimigo, mas não o Esquadrão.',
    );
    expect(
      catalog['to be served consecutively with your existing sentence.'],
      'para ser cumprida consecutivamente à sua pena atual.',
    );
    expect(
      catalog['Squad has no base to return to and no homeless camp found. Canceling departure.'],
      'O esquadrão não tem base para retornar e nenhum acampamento de desabrigados foi encontrado. Cancelando a saída.',
    );
    expect(
      catalog["instructing a female anchor to 'slim down or get a new job'."],
      "instruindo uma apresentadora a 'emagrecer ou conseguir um novo emprego'.",
    );
    expect(
      catalog["\"All we are saying is give fleas a chance.\""],
      "\"Tudo o que dizemos é: deem uma chance às pulgas.\"",
    );
    expect(
      catalog["\"All we are saying is give peace a chance.\""],
      "\"Tudo o que dizemos é: deem uma chance à paz.\"",
    );
    expect(
      catalog["\"Keep Calm and Carry On\""],
      "\"Mantenha a calma e siga em frente\"",
    );
    expect(
      catalog["\"Put some clothes on before I call the cops.\""],
      "\"Vista-se antes que eu chame a polícia.\"",
    );
    expect(
      catalog["\"You got it. Let them go, and we're done.\""],
      "\"Isso mesmo. Solte-os e acabamos.\"",
    );
    expect(
      catalog['the heat your hackers bring onto their safehouse can be very '],
      'a atenção policial que seus hackers atraem para o esconderijo deles pode ser muito ',
    );
    expect(catalog['strike down anti-drug laws'], 'revogar leis antidrogas');
    expect(
      catalog['strike down redistributive taxes'],
      'revogar impostos redistributivos',
    );
    expect(
      catalog['Uses Computers.  Requires a Hacker Den.'],
      'Usa Computadores.  Requer um Covil de Hackers.',
    );
    expect(catalog['HACKER DEN'], 'COVIL DE HACKERS');
    expect(
      catalog["Oh, uh... I don't think we can date, I don't have a pronoun."],
      'Ah, hum... Acho que não podemos namorar; não tenho um pronome.',
    );
    expect(
      catalog["\"Uh, maybe you should wash... replace... those clothes.\""],
      "\"Hum, talvez você devesse lavar... substituir... essas roupas.\"",
    );
    expect(
      catalog["Nah, I don't find you trans folks attractive."],
      'Não, não acho vocês pessoas trans atraentes.',
    );
    expect(
      catalog['a crowded movie theater lobby'],
      'um saguão de cinema lotado',
    );
    expect(
      catalog['UNDER ATTACK: ESCAPE OR ENGAGE'],
      'SOB ATAQUE: FUGIR OU ENFRENTAR',
    );
    expect(
      catalog['a secluded park bench at night'],
      'um banco de praça isolado à noite',
    );
    expect(
      catalog['pedophile and a groomer, by the way."'],
      'pedófila e aliciadora de menores, aliás."',
    );
    expect(
      catalog['The defense is really slick.'],
      'A defesa é muito bem articulada.',
    );
    expect(
      catalog['"That meme is older than dirt." <shakes head>'],
      '"Esse meme é mais velho que a própria terra." <balança a cabeça>',
    );
    expect(
      catalog['{city} - A new book has quickly risen to the top of the bestseller lists, {bookTitle}.  The author, a former abortion doctor, has dedicated {authorPossessive} retirement to discouraging women from having abortions.  The book includes many stories about women who regret having abortions and interviews with adult survivors of failed abortions.  Reviews say that the book is powerful and moving, and many readers have changed the way they think about the morality of abortion.&r  According to U.S. Representative {politicianName}, one of the most vocal pro-life representatives in Congress, the book is "a clear message to Americans, calling on us to {callToAction}."&r'],
      contains('ex-médico abortista'),
    );
    expect(catalog['{name} unlocks the cell!'], '{name} destranca a cela!');
    expect(
      catalog['President {name} has been impeached for corruption.'],
      'O presidente {name} sofreu impeachment por corrupção.',
    );
    expect(
      catalog['secret intelligence files'],
      'arquivos de inteligência secreta',
    );
    expect(
      catalog['compromising files about another Judge'],
      'arquivos comprometedores sobre outro juiz',
    );
    expect(catalog['No one can do the job.'], 'Ninguém pode fazer o trabalho.');
    expect(
      catalog['All of the targets are too dangerous.'],
      'Todos os alvos são perigosos demais.',
    );
    expect(catalog['Police Officer'], 'Oficial de Polícia');
    expect(catalog['Chief of Police'], 'Chefe de Polícia');
    expect(catalog['via video chat.'], 'por videochamada.');
    expect(catalog['questioning'], 'interrogatório');
    expect(catalog['murder'], 'homicídio');
    expect(
      catalog['{name} is reporting in at the {location}.'],
      '{name} está se apresentando em {location}.',
    );
    expect(
      catalog['{name} gets high off drugs smuggled into the prison.'],
      '{name} fica chapado com drogas contrabandeadas para a prisão.',
    );
    expect(
      catalog['{name} will hit the streets and cause trouble.'],
      '{name} vai às ruas causar problemas.',
    );
    expect(
      catalog['C - Spend a week and {price} on a cheap vacation (stands up other dates).'],
      'C - Passar uma semana de férias por {price} (cancela outros encontros).',
    );
    expect(
      catalog['CABLE NEWS BIAS REVEALED'],
      'VIÉS DAS NOTÍCIAS A CABO REVELADO',
    );
    expect(
      catalog['{name} asks {lead} if {leadPronoun} ever think about Jesus.'],
      '{name} pergunta a {lead} se {leadPronoun} já pensa em Jesus.',
    );
    expect(
      catalog['{name} asks {lead} if {leadPronoun} ever thinks about Jesus.'],
      '{name} pergunta a {lead} se {leadPronoun} já pensa em Jesus.',
    );
    expect(
      catalog['{leadHisHer} mind if {leadHeShe} thinks '],
      'mente {leadHisHer} se {leadHeShe} pensa ',
    );
    expect(
      catalog['matter to {hostagePronoun}.'],
      'são importantes para {hostagePronoun}.',
    );
    expect(
      catalog['for {hostagePronoun}, then encourages {obj} to '],
      'para {hostagePronoun}, então incentiva {obj} a ',
    );
    expect(
      catalog['What name will you use for this {type} in {pronoun} presence?'],
      'Que nome você usará para este {type} enquanto {pronoun} estiver presente?',
    );
    expect(
      catalog['B - {name} expects to be paid for {hisHer} time.'],
      'B - {name} espera receber pelo tempo {hisHer}.',
    );
    expect(
      catalog['looks like {heShe} might be convinced.'],
      'parece que {heShe} está se convencendo.',
    );
    expect(catalog['bastard'], 'canalha');
    expect(catalog['[jerk]'], '[babaca]');
    expect(catalog['immigrant'], 'imigrante');
    expect(
      catalog.values.singleWhere(
        (value) => value.startsWith('{city} - A caçada nacional terminou'),
      ),
      contains('A pessoa tinha o status de {immigrationStatus}'),
    );
    expect(
      catalog.values.singleWhere(
        (value) => value.startsWith('{city} - Uma empresa local foi acusada'),
      ),
      contains('uma pessoa negra que é {person}'),
    );
  });

  test('site action labels translate as complete options', () {
    const expected = {
      'W,A,D,X - Move, ': 'W,A,D,X - Mover, ',
      'G - Get, ': 'G - Pegar, ',
      'M - Map, ': 'M - Mapa, ',
      'E - Equip, ': 'E - Equipar, ',
      'S - Stall, ': 'S - Parar, ',
      'L - Load, ': 'L - Carregar, ',
      'O - Order, ': 'O - Ordenar, ',
      'U - Graffiti, ': 'U - Fazer grafite, ',
      'U - Use, ': 'U - Usar, ',
      'V - Sneak, ': 'V - Esgueirar-se, ',
      'V - Flee, ': 'V - Fugir, ',
      'F - Fight, ': 'F - Lutar, ',
      'K - Kidnap, ': 'K - Sequestrar, ',
      'T - Talk, ': 'T - Falar, ',
      'R - Rescue, ': 'R - Resgatar, ',
      'R - Release, ': 'R - Libertar, ',
      'R - Reorganize, ': 'R - Reorganizar, ',
      'D - Buy weapons.': 'D - Comprar armas.',
      'D - Buy weapons while naked.': 'D - Comprar armas enquanto está nu.',
    };

    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
  });

  test('short contextual phrases keep their intended meaning', () {
    expect(
      catalog['a SWAT team descends on the location'],
      'uma equipe da SWAT invade o local',
    );
    expect(catalog['Fuck The Police Day'], 'Dia de FODA-SE A POLÍCIA');
    expect(
      catalog['make shy children fit in'],
      'fazer crianças tímidas se enturmarem',
    );
    expect(
      catalog['The Liberal Guardian runs a story featuring salacious love letters from a major CEO '],
      'O Guardião Liberal publica uma matéria com cartas de amor picantes de um CEO importante ',
    );
    expect(
      catalog['some neo-Nazi memorabilia'],
      'alguns itens de memorabilia neonazista',
    );
    expect(
      catalog['some Conservative memoribilia'],
      'alguns itens de memorabilia conservadora',
    );
    expect(
      catalog['Welcome to the NPP Nuclear Plant. Please enjoy'],
      'Bem-vindo à Usina Nuclear NPP. Por favor, aproveite',
    );
    expect(catalog['V - View Changelog'], 'V - Ver registro de alterações');
  });

  test('reviewed UI and dialogue translations preserve gameplay context', () {
    expect(
      catalog["\"Are you Jamaican?  Cuz Jamaican me horny.\""],
      '"Você é da Jamaica? Porque já me deixou com tesão."',
    );
    expect(
      catalog["\"Let's play trains...  you can sit on my face and I will chew chew chew.\""],
      '"Vamos brincar de trem... você pode sentar na minha cara e eu vou fazer tchu-tchu-tchu."',
    );
    expect(
      catalog["\"Are you tired?  You've been running around in my thoughts all day.\""],
      '"Você está cansado? Você passou o dia todo correndo pela minha cabeça."',
    );
    expect(
      catalog["\"If I said you had a nice body, would you hold it against me?\""],
      '"Se eu dissesse que você tem um corpo bonito, deixaria eu encostar ele em mim?"',
    );
    expect(
      catalog['"Bi~ the way, are you free tonight?"'],
      '"Bi~ falando nisso, você está livre esta noite?"',
    );
    expect(
      catalog['"I\'d love to see something swell."'],
      '"Adoraria ver uma coisa crescer."',
    );
    expect(
      catalog['"Do you want to see something swell?"'],
      '"Quer ver uma coisa crescer?"',
    );
    expect(
      catalog['"What do you say we go behind a rock and get a little boulder?"'],
      '"O que você acha de irmos atrás de um rochedo e ficarmos um pouquinho mais ousados?"',
    );
    expect(catalog['"Fucking LCS bullshit..."'], '"Que merda de LCS..."');
    expect(
      catalog['rumbles disinterestedly.'],
      'ronca o motor com desinteresse.',
    );
    expect(
      catalog['"Daaaaaamn {girl}, I want to wrap your legs around my face and '],
      '"Caramba, {girl}, eu quero envolver suas pernas em volta do meu rosto e ',
    );
    expect(
      catalog['"If I could change the alphabet baby, I would put the U and I together!"'],
      '"Se eu pudesse mudar o alfabeto, baby, eu uniria o U e o I!"',
    );
    expect(
      catalog['"Wanna play army?  You lie down and I\'ll blow you away."'],
      '"Quer brincar de soldado? Deite-se que eu te explodo."',
    );
    expect(
      catalog["\"I can't let you take that in.\""],
      '"Não posso deixar você levar isso para dentro."',
    );
    expect(catalog['Eyedropper (I)'], 'Conta-gotas (I)');
    expect(catalog[' (Under Siege)'], ' (Sob Cerco)');
    expect(catalog['"[Yes.  Yes, I do.]"'], '"[Sim. Sim, tenho.]"');
    expect(catalog['"[No!] '], '"[Não!] ');
    expect(
      catalog['"Do you work for the post office? '],
      '"Trabalha para os correios? ',
    );
    expect(
      catalog['THIS IS THE VIPER!   STAND AWAY!'],
      'ESTE É O VIPER!   AFASTE-SE!',
    );
    expect(
      catalog.values.where((value) => RegExp(r'\bECL\b').hasMatch(value)),
      isEmpty,
    );
  });

  test('recent context audit keeps idioms and composed fragments grammatical', () {
    expect(
      catalog["\"That's sick.  I can do sick tonight.\""],
      '"Isso é doentio. Posso fazer algo doentio hoje à noite."',
    );
    expect(
      catalog["\"Were you dropped as a child?\""],
      '"Você caiu de cabeça quando era criança?"',
    );
    expect(
      catalog["\"You got anything to smoke on you?\" "],
      '"Você tem algo para fumar aí?" ',
    );
    expect(catalog['The CCS has been broken!'], 'O CCS foi desmantelado!');
    expect(catalog['Great Person'], 'Pessoa Notável');
    expect(
      catalog['You see a display case containing {item}.'],
      'Você vê uma vitrine contendo {item}.',
    );
    expect(
      catalog['{pName} seizes {eName} from behind and warns {himHer} {warnMessage}'],
      '{pName} agarra {eName} por trás e avisa {himHer} {warnMessage}',
    );
    expect(
      catalog['the owner of the house seemed very frantic about some missing property.'],
      'o dono da casa parecia muito aflito por causa de alguns bens desaparecidos.',
    );
    expect(
      catalog['looks around cautiously, unsure what to make of this.'],
      'olha ao redor com cautela, sem saber o que pensar disso.',
    );
    expect(
      catalog['Your artists will put their own names out there and gain in street '],
      'Seus artistas divulgarão seus próprios nomes e ganharão ',
    );
    expect(
      catalog['credibility, gaining juice over time. Tagging caps out at 50 '],
      'credibilidade nas ruas, ganhando energia com o tempo. As pichações chegam ao limite de 50 ',
    );
    expect(
      catalog['Recruiting is a safe way to meet people of a specific job.  Not '],
      'Recrutar é uma forma segura de conhecer pessoas de uma profissão específica.  Não ',
    );
    expect(
      catalog['looking out of place. Obvious displays of heavier armor are '],
      'parecer fora de lugar. Sinais óbvios de armaduras mais pesadas são ',
    );
    expect(
      catalog['The entire thing is caught on video by a passerby and it '],
      'Tudo é gravado em vídeo por um transeunte e ',
    );
    expect(
      catalog['world has been changed by the experience.'],
      'mundo foi mudada pela experiência.',
    );
    expect(catalog['Intel computer'], 'Computador Intel');
    expect(catalog['delivery worker'], 'entregador');
    expect(
      catalog['"Stop, drop and roll, baby.  You are on fire."'],
      '"Pare, deite-se e role, querida. Você está pegando fogo."',
    );
    expect(
      catalog['and edgy your merch is. You\'re just not cool enough for your merch '],
      'e ousada é sua mercadoria. Você simplesmente não é descolado o suficiente para sua mercadoria ',
    );
    expect(
      catalog['edgy your art is. You\'re just not cool enough for your art to draw '],
      'ousada é sua arte. Você simplesmente não é descolado o suficiente para sua arte atrair ',
    );
    expect(
      catalog['some blog posts up on the internet, but it will take a long time '],
      'algumas publicações em blogs na internet, mas vai levar muito tempo ',
    );
    expect(
      catalog['anyone write or stream regularly to publish a special edition, but '],
      'alguém escreva ou transmita regularmente para publicar uma edição especial, mas ',
    );
    expect(
      catalog['The government works to accommodate potential immigrants.'],
      'O governo trabalha para acolher potenciais imigrantes.',
    );
    expect(
      catalog['  The events took place {locationPhrase}, known for its rich and snooty residents.  '],
      '  Os eventos ocorreram {locationPhrase}, local conhecido por seus moradores ricos e esnobes.  ',
    );
    expect(
      catalog['  The events took place {locationPhrase}, known for its Extreme Conservative Bias.  '],
      '  Os eventos ocorreram {locationPhrase}, local conhecido por seu viés conservador extremo.  ',
    );
    expect(
      catalog['The road is lined with trees, their branches a blur.'],
      'A estrada é ladeada por árvores; os galhos passam como borrões.',
    );
    expect(catalog['The broadcast is mediocre.'], 'A transmissão é medíocre.');
  });

  test('pickup-line success responses preserve puns and innuendo', () {
    expect(
      catalog['"Let\'s play squirrel.  I\'ll bust a nut in your hole."'],
      '"Vamos brincar de esquilo. Vou gozar no seu buraco."',
    );
    expect(
      catalog['Because I could have sworn you were checking out my package."'],
      '"Porque eu poderia jurar que você estava secando meu pacote."',
    );
    expect(
      catalog['"Yeah, and you\'re going to repay me tonight."'],
      '"É, e você vai ter que me retribuir isso hoje à noite."',
    );
    expect(
      catalog['"I hope we\'re shooting blanks, soldier.  I\'m out of condoms."'],
      '"Espero que estejamos atirando em branco, soldado. Estou sem camisinhas."',
    );
    expect(
      catalog['"They make a yummy bedtime snack."'],
      '"Eles dariam um quitute delicioso na hora de dormir."',
    );
    expect(
      catalog['"Can\'t help you there, but I can show you something slick."'],
      '"Não posso te ajudar nisso, mas posso te mostrar algo bem escorregadio."',
    );
    expect(
      catalog['"As long as you handle your letters with care, I\'m all for it."'],
      '"Desde que una o U e o I com cuidado, por mim tudo bem."',
    );
    expect(
      catalog['"My sex could do even more."'],
      '"Meu sexo poderia te deixar ainda mais nervoso."',
    );
    expect(
      catalog['"Want me to keep \'em on in bed?"'],
      '"Quer que eu deixe os sapatos na cama?"',
    );
    expect(
      catalog['"Sounds like conditions are right for me'],
      '"Parece que as condições estão maduras para mim',
    );
    expect(
      catalog['to seize your means of reproduction."'],
      'expropriar os seus meios de reprodução."',
    );
  });

  test(
    'pickup-line failure responses preserve insults, puns, and stage directions',
    () {
      expect(
        catalog["'Cause you're inspiring an uprising in my lower class.\""],
        'Porque você está inspirando um levante na minha classe trabalhadora."',
      );
      expect(
        catalog["'Cause I seem to be inspiring an uprising in your lower class.\""],
        'Porque parece que estou inspirando um levante na sua classe trabalhadora."',
      );
      expect(
        catalog["'Cause you're bringing some heat to my lower class.\""],
        'Porque você está esquentando a minha classe trabalhadora."',
      );
      expect(
        catalog['"You\'re such an asshole!" <pouts>'],
        '"Você é um babaca!" <faz beicinho>',
      );
      expect(
        catalog['"You\'re big everywhere, fatass." <laughs>'],
        '"Você é grandão em tudo, seu gorducho." <risada>',
      );
      expect(
        catalog['"I don\'t approve of your hi-carb diet." <starts ranting about nutrition>'],
        '"Não curto sua dieta de bolinho industrializado." <começa a discursar sobre nutrição>',
      );
      expect(
        catalog['"I\'m way outta your league, scumbag." <grabs pepper spray>'],
        '"Estou muito acima do seu nível, canalha." <pega o spray de pimenta>',
      );
      expect(
        catalog['"Not after I do this." <shits pants>'],
        '"Não depois que eu fizer isto." <caga nas calças>',
      );
      expect(
        catalog['"Sure, here ya go..." <writes wrong number>'],
        '"Claro, aqui está..." <anota um número errado>',
      );
      expect(
        catalog['"These boxes aren\'t addressed to you." <turns away>'],
        '"Estas caixas não são endereçadas a você." <se afasta>',
      );
      expect(
        catalog['"Eew, no, gross." <turns away>'],
        '"Eca, não, nojento." <se afasta>',
      );
      expect(
        catalog['"If I could change the alphabet baby, I would put the U and I together!"'],
        '"Se eu pudesse mudar o alfabeto, baby, eu uniria o U e o I!"',
      );
      expect(
        catalog['"Hot damn.  You\'re built like a brick shithouse, {honey}."'],
        '"Caramba. Você é forte que nem uma latrina de tijolo, {honey}."',
      );
    },
  );

  test('LGBT rejection pool preserves idioms and insult tone', () {
    expect(catalog["No, I'm no chaser."], 'Não, não sou chaser.');
    expect(catalog["I don't swing that way."], 'Não curto desse lado.');
    expect(
      catalog["Did somebody tell you I'm gay? 'Cause I'm not."],
      'Alguém te disse que sou gay? Porque não sou.',
    );
    expect(
      catalog["Heh, that's funny. And gay."],
      'Heh, isso é engraçado. E gay.',
    );
    expect(
      catalog["I'm only bi when I'm drunk, and I'm not drunk."],
      'Eu só sou bissexual quando estou bêbado, e não estou bêbado.',
    );
    expect(
      catalog['Oh lawd have mercy, the libs are tryin\' ta trans my gender.'],
      'Oh meu Deus, tem misericórdia, os liberais estão tentando transicionar meu gênero.',
    );
    expect(catalog['a man'], 'um homem');
    expect(catalog['a woman'], 'uma mulher');
    expect(
      LcsI18n.processString(
        "Hot damn! {person} is into me! I'm not even into {people}.",
        {'person': 'Uma mulher', 'people': 'garotas'},
      ),
      'Caramba! Uma mulher está a fim de mim! Eu nem curto garotas.',
    );
    expect(
      LcsI18n.processString('Wait, with {person}? I... I could, but... no.', {
        'person': LcsI18n.tr('a man'),
      }),
      'Espera, com um homem? Eu... eu até poderia, mas... não.',
    );
    expect(
      LcsI18n.processString(
        'Great. The only person willing to be with me is {person}.',
        {'person': LcsI18n.tr('a woman')},
      ),
      'Ótimo. A única pessoa disposta a ficar comigo é uma mulher.',
    );
  });

  test('newspaper satire keeps ironic police and pundit voice', () {
    expect(
      catalog.values.singleWhere(
        (value) => value.contains('Fábrica de Confissões'),
      ),
      allOf(
        contains('notícias falsas'),
        contains('verdadeira confissão falsa'),
        contains('licença remunerada'),
      ),
    );
    expect(
      catalog.values.singleWhere(
        (value) =>
            value.startsWith('Washington, DC - O FBI pode estar de olho'),
      ),
      allOf(
        contains('indesejáveis'),
        contains('há privacidade e há privacidade'),
        contains('espalhando acusações por aí'),
      ),
    );
  });

  test('meme and pun pickups keep source flavor where possible', () {
    expect(
      catalog['All my base, are belong to you."'],
      'Toda a sua base são pertencem a você."',
    );
    expect(
      catalog['"If you were a laser, you\'d be set on \'stunning\'."'],
      '"Se você fosse um laser, estaria no modo \'atordoante\'."',
    );
    expect(
      catalog['"Is that a keg in your pants?  Cuz I\'d love to tap that ass."'],
      '"É um barril nas suas calças? Porque eu adoraria abrir essa torneira."',
    );
    expect(
      catalog["it's a blin wayzo thing, you wouldn't understand."],
      'é coisa de blin wayzo, você não entenderia.',
    );
    expect(catalog['Cuba'], 'Cuba');
    expect(
      catalog['the fruits, nuts, and flakes of the environmentalist left'],
      'as frutas, as nozes e os malucos da esquerda ambientalista',
    );
    expect(
      catalog['"It\'s you!!  Somebody set up us the bomb.  Move \'Zig\'.  For great justice."'],
      '"É você!! Alguém nos armou a bomba. Move \'Zig\'. Por grande justiça."',
    );
    expect(
      catalog['"Not my problem..." {name} <turns away>'],
      '"Não é problema meu..." {name} <se afasta>',
    );
  });

  test('additional pickup-line failure responses preserve stage directions', () {
    expect(
      catalog['"Go use a real bathroom, ya hick." <points towards bathroom>'],
      '"Vá usar um banheiro de verdade, seu caipira." <aponta para o banheiro>',
    );
    expect(
      catalog['"You fuck squirrels?" <looks dumbfounded>'],
      '"Você fode esquilos?" <parece estupefato>',
    );
    expect(
      catalog['"I hate puns!  You suck at comedy." <frowns>'],
      '"Odeio trocadilhos! Você é péssimo em comédia." <franze a testa>',
    );
    expect(
      catalog['"Yes, now go away." <points to exit>'],
      '"Sim, agora vá embora." <aponta para a saída>',
    );
    expect(
      catalog['"We got a kindergarten dropout over here!" <points and laughs>'],
      '"Temos um aluno que abandonou o jardim de infância aqui!" <aponta e ri>',
    );
    expect(
      catalog['"I\'m about to put a voodoo curse on yo ass..." <starts chanting>'],
      '"Vou lançar uma maldição vodu na sua bunda..." <começa a entoar cantos>',
    );
    expect(
      catalog['"No, I don\'t want to infect anyone else with herpes." <sighs>'],
      '"Não, não quero infectar mais ninguém com herpes." <suspira>',
    );
    expect(
      catalog['"That meme is older than dirt." <shakes head>'],
      '"Esse meme é mais velho que a própria terra." <balança a cabeça>',
    );
    expect(
      catalog['"Touch me and you\'ll regret it." <crosses arms>'],
      '"Toque-me e você se arrependerá." <cruza os braços>',
    );
    expect(
      catalog['"Yes, I\'m an alien, you inferior Earth scum." <reaches for ray gun>'],
      '"Sim, sou um alienígena, sua escória inferior da Terra." <pega a arma de raios>',
    );
    expect(
      catalog['"I don\'t believe in astrology, you ignoramus." <blinds you with science>'],
      '"Eu não acredito em astrologia, seu ignorante." <cega você com a ciência>',
    );
    expect(
      catalog['"At least then you\'d be liquidated." <stares intently>'],
      '"Pelo menos você seria liquefeito." <olha fixamente>',
    );
    expect(
      catalog['"This ain\'t Brokeback Mountain, son."'],
      '"Isto não é a Montanha Brokeback, filho."',
    );
    expect(
      catalog['"The last thing I need is another sex scandal."'],
      '"A última coisa que preciso é de outro escândalo sexual."',
    );
  });

  test('major newspaper satire keeps ironic voice and grammar', () {
    final justiceValues = catalog.entries
        .where(
          (entry) => entry.key.startsWith(
            '{city} - The conviction of confessed serial killer '
            '{serialKiller}',
          ),
        )
        .map((entry) => entry.value)
        .toList();
    expect(justiceValues, hasLength(4));
    for (final value in justiceValues) {
      expect(
        value,
        allOf(
          contains('tribunal de apelações notoriamente liberal daqui'),
          contains('crise econômica atual'),
        ),
      );
    }
    expect(
      justiceValues.where(
        (value) => value.contains('assassino em série confesso'),
      ),
      hasLength(2),
    );
    expect(
      justiceValues.where(
        (value) => value.contains('Obrigado por me salvar de mim mesmo'),
      ),
      hasLength(2),
    );
    expect(
      justiceValues.where(
        (value) => value.contains('assassina em série confessa'),
      ),
      hasLength(1),
    );
    expect(
      justiceValues.where(
        (value) => value.contains('Obrigada por me salvar de mim mesma'),
      ),
      hasLength(1),
    );
    expect(
      justiceValues.where(
        (value) => value.contains('assassine em série confesse'),
      ),
      hasLength(1),
    );
    expect(
      justiceValues.where(
        (value) => value.contains('Obrigade por me salvar de mim mesme'),
      ),
      hasLength(1),
    );
    expect(
      catalog.values.singleWhere(
        (value) =>
            value.contains('indústria de alimentos geneticamente modificados'),
      ),
      allOf(
        contains('este incrível novo produto na verdade {benefit}'),
        contains('Aquela história de {incident} é pura {hooey}'),
        contains('pura {hooey}'),
        contains('padrão ético superior'),
      ),
    );
    expect(
      catalog['siege on your safehouse.  The enemy is ready for you, and'],
      'cerco ao seu esconderijo.  Os inimigos estão prontos para você, e',
    );
    expect(
      catalog.values.singleWhere(
        (value) =>
            value.startsWith('{city} - A poluição talvez não seja tão ruim'),
      ),
      contains('só precisa tirar um fôlego neste caso'),
    );
    expect(
      catalog.values.singleWhere(
        (value) => value.startsWith('{city} - Agentes mascarados da ICE'),
      ),
      allOf(
        contains('Não merecem ser tratadas assim'),
        contains('deixar nossas comunidades serem aterrorizadas'),
      ),
    );
  });

  test('pickup puns stay consistent across variants', () {
    expect(
      catalog['"Winter\'s coming.  You\'d better bust more than one."'],
      '"O inverno está chegando. É melhor estourar mais de uma."',
    );
    expect(
      catalog['"Winter\'s coming.  I\'d better bust more than one."'],
      '"O inverno está chegando. É melhor eu estourar mais de um."',
    );
    expect(
      catalog['"Hey pop tart, fancy coming in my toaster of love?"'],
      '"Ei, tortinha, gostaria de entrar na minha torradeira do amor?"',
    );
    expect(
      catalog['"Hey, fancy letting my pop tart into your toaster of love?"'],
      '"Que tal deixar minha tortinha entrar na sua torradeira do amor?"',
    );
    expect(
      catalog['"Come to me armed, and I\'ll tell you to take a hike."'],
      '"Venha armado falar comigo e eu mando você cair fora."',
    );
    expect(
      catalog['"If I said you had a nice body, would you hold it against me?"'],
      '"Se eu dissesse que você tem um corpo bonito, deixaria eu encostar ele em mim?"',
    );
    expect(
      catalog['"Are you Jamaican?  Cuz Jamaican me horny."'],
      '"Você é da Jamaica? Porque já me deixou com tesão."',
    );
    expect(
      catalog['"What do you say we go behind a rock and get a little boulder?"'],
      '"O que você acha de irmos atrás de um rochedo e ficarmos um pouquinho mais ousados?"',
    );
    expect(
      catalog['"Oooo, we should get stoned too!  He he."'],
      '"Oooo, a gente também devia ficar chapado! He he."',
    );
    expect(
      catalog['"Tonight?  I can make space for a gay old time."'],
      '"Hoje à noite? Posso abrir espaço para uma noitada bem gay."',
    );
  });

  test('pickup innuendo and CEO critique fragments stay idiomatic', () {
    expect(
      catalog['"Wanna play army?  You lie down and I\'ll blow you away."'],
      '"Quer brincar de soldado? Deite-se que eu te explodo."',
    );
    expect(
      catalog['"Do you want to see something swell?"'],
      '"Quer ver uma coisa crescer?"',
    );
    expect(
      catalog['"I\'d love to see something swell."'],
      '"Adoraria ver uma coisa crescer."',
    );
    expect(
      catalog['"I\'d rather feel something swell."'],
      '"Prefiro sentir uma coisa crescer."',
    );
    expect(
      catalog['"I\'d rather let you feel something swell."'],
      '"Prefiro deixar você sentir uma coisa crescer."',
    );
    expect(
      catalog['"Stand still so I can pick you up!"'],
      '"Fique parado para eu poder te cantar!"',
    );
    expect(
      catalog['Because I can\'t help but check out your package."'],
      'Porque não consigo deixar de secar seu pacote."',
    );
    expect(
      catalog['"Because I could have sworn you were checking out my packages."'],
      '"Porque eu poderia jurar que você estava secando meus pacotes."',
    );
    expect(
      catalog['"I know I\'ve seen you on the back of a milk carton, '],
      '"Sei que já te vi na caixa de leite de desaparecido, ',
    );
    expect(
      catalog['imprisoned and tortured an intern'],
      'prendeu e torturou um estagiário',
    );
    expect(
      catalog['breastfed from a lactating woman'],
      'mamou numa mulher lactante',
    );
    expect(
      catalog['I just tried it myself and I feel like a million bucks!  *Coughs up blood*  I\'m OK, that\'s just ketchup'],
      contains('ketchup'),
    );
    expect(
      catalog['leftists suffering from the mental disorder chemophobia'],
      contains('quimofobia'),
    );
  });

  test('major_event and pickup fragments compose without grammar bugs', () {
    final pensionKey = englishCatalog.keys.singleWhere(
      (key) => key.contains('cutting pensions {cutAmount}'),
    );
    final pensionStory = catalog[pensionKey]!;
    for (final cutAmount in {
      'by 50%': 'em 50%',
      'by 75%': 'em 75%',
      'entirely': 'por completo',
    }.entries) {
      final composed = pensionStory.replaceAll(
        '{cutAmount}',
        catalog[cutAmount.key]!,
      );
      expect(
        composed,
        contains('cortaria as pensões ${cutAmount.value}'),
        reason: cutAmount.key,
      );
    }
    expect(pensionStory, isNot(contains('em {cutAmount}')));

    expect(catalog['fucked'], 'fodeu');
    expect(
      catalog['the arresting officers "favors"'],
      '"favores" aos policiais que prenderam',
    );
    expect(
      catalog['to let the officers join in'],
      'deixar os oficiais participarem',
    );
    expect(catalog['lost his {swear} mind'], 'perdeu o juízo, {swear}');
    expect(
      catalog["'Cause you're inspiring an uprising in my lower class.\""],
      'Porque você está inspirando um levante na minha classe trabalhadora."',
    );
    expect(
      catalog['"Hot damn.  You\'re built like a brick shithouse, {honey}."'],
      '"Caramba. Você é forte que nem uma latrina de tijolo, {honey}."',
    );
    expect(
      catalog['screamed "Fuck the police those goddamn motherfuckers.  I got a fucking ticket this morning and I\'m fucking pissed as shit."'],
      contains('multa'),
    );
    expect(
      catalog['pass new laws to protect the most vulnerable children '],
      'aprovar novas leis para proteger as crianças mais vulneráveis ',
    );
    expect(
      catalog['in our society from being slaughtered by Liberals'],
      'em nossa sociedade de serem massacrados pelos Liberais',
    );
  });

  test('drug and gang names stay proper in narrative fragments', () {
    expect(catalog['LSD'], 'LSD');
    expect(catalog['MDMA'], 'MDMA');
    expect(catalog['Crips'], 'Crips');
    expect(catalog['Bloods'], 'Bloods');

    const gangKey =
        'poisoned the guard with drugs smuggled into the prison by the {gang}';
    expect(
      catalog[gangKey],
      'envenenado o guarda com drogas introduzidas na prisão pela gangue {gang}',
    );
    expect(
      LcsI18n.processString(catalog[gangKey]!, {
        'gang': catalog['Crips']!,
      }, noTranslate: true),
      'envenenado o guarda com drogas introduzidas na prisão pela gangue Crips',
    );
  });

  test('generated cultural labels stay names outside explanatory prose', () {
    expect(catalog['Emo'], 'Emo');
    expect(catalog['Hippie'], 'Hippie');
    expect(catalog['Punk'], 'Punk');
    expect(catalog['Emo'], isNot(contains('(')));
    expect(catalog['Hippie'], isNot(contains('(')));
    expect(catalog['Punk'], isNot(contains('(')));
  });

  test('newspaper fragments and pickup idioms avoid literal mistranslations', () {
    expect(
      catalog['"Fuck me if I\'m wrong but you want to kiss me, right?"'],
      '"Me fode se eu estiver errado, mas você quer me beijar, certo?"',
    );
    expect(
      catalog['"This isn\'t a goth club, ripped clothes don\'t cut it here."'],
      '"Isto não é um clube gótico; roupas rasgadas não servem aqui."',
    );
    expect(
      catalog['"This isn\'t a goth club, bloody clothes don\'t cut it here."'],
      '"Isto não é um clube gótico; roupas ensanguentadas não servem aqui."',
    );
    expect(
      catalog['documenting a conspiracy to coordinate rents across multiple major land ownership companies.'],
      startsWith('documentando'),
    );
    expect(
      catalog['documenting the use of an AI system specifically designed to coordinate rent price fixing.'],
      startsWith('documentando'),
    );
    expect(
      catalog['documenting overmedication as a form of chemical restraint.'],
      startsWith('documentando'),
    );
    expect(
      catalog['Ho, shit! I dig it, but you know... I could never be seen sayin\' yes.'],
      'Puta merda, curti! Mas sabe... nunca poderia ser visto dizendo sim.',
    );
    expect(
      catalog.values.singleWhere(
        (value) => value.contains('preguiçoso de merda'),
      ),
      contains('Me passaram para trás'),
    );
    expect(
      catalog.values.singleWhere(
        (value) => value.contains('ex-médico abortista'),
      ),
      allOf(contains('O autor'), isNot(contains('A autora'))),
    );
    expect(
      catalog['tampering with lab animals'],
      'manipulação indevida de animais de laboratório',
    );
    expect(catalog['an end.&r'], 'de vez.&r');
    expect(catalog['One vehicle crashed.  '], 'Um veículo bateu.  ');
  });

  test(
    'police-siege newspaper fragments agree with plural subjects and join',
    () {
      const fragments = {
        'escaped from a police siege yesterday, according ':
            'escaparam de um cerco policial ontem, de acordo ',
        'escaped from police officers during a raid yesterday, according ':
            'escaparam dos policiais durante uma batida ontem, de acordo ',
        'fought off a police raid yesterday, according ':
            'repeliram uma batida policial ontem, de acordo ',
        'violently broke a police siege yesterday, according ':
            'romperam violentamente um cerco policial ontem, de acordo ',
      };
      const endings = {
        'to a spokesperson from the police department.':
            'com um porta-voz da polícia.',
        'to a Liberal Crime Squad spokesperson.':
            'com um porta-voz do Esquadrão do Crime Liberal.',
      };

      for (final entry in fragments.entries) {
        expect(catalog[entry.key], entry.value);
        for (final ending in endings.entries) {
          final story = [
            'Membros do Esquadrão do Crime Liberal ',
            LcsI18n.tr(entry.key),
            LcsI18n.tr(ending.key),
          ].join();
          expect(story, contains('Membros do Esquadrão do Crime Liberal '));
          expect(
            story,
            isNot(contains('Membros do Esquadrão do Crime Liberal escapou')),
          );
          expect(story, isNot(contains('de acordoa')));
          expect(story, endsWith(ending.value));
        }
      }
    },
  );

  test('Portuguese crime lists translate both conjunction separators', () {
    expect(catalog[' and '], ' e ');
    expect(catalog[', and '], ', e ');

    final displayNews = File(
      'lib/newspaper/display_news.dart',
    ).readAsStringSync();
    expect(displayNews, contains('story += LcsI18n.tr(" and ");'));
    expect(displayNews, contains('story += LcsI18n.tr(", and ");'));

    final regular = [
      'homicídio',
      'violência',
      'roubo',
      'arrombamento',
    ].sublist(0, 3).join(', ');
    final elite = ['homicídio', 'violência', 'roubo'].sublist(0, 2).join(', ');
    expect(
      '$regular${LcsI18n.tr(" and ")}arrombamento',
      'homicídio, violência, roubo e arrombamento',
    );
    expect(
      '$elite${LcsI18n.tr(", and ")}roubo',
      'homicídio, violência, e roubo',
    );
  });

  test('monthly loot expose fragments translate before story assembly', () {
    expect(
      catalog['showing a pattern of unfair evictions.'],
      'mostrando um padrão de despejos injustos.',
    );
    expect(
      catalog['documenting neglect caused by chronic understaffing.'],
      'documentando negligência causada por falta crônica de pessoal.',
    );
    expect(
      catalog['sexually assaulting animals.'],
      'agredindo sexualmente animais.',
    );
    expect(
      catalog['mandating negative coverage of Liberal politicians.'],
      'determinando cobertura negativa de políticos Liberais.',
    );
    expect(
      catalog['to systematically promote hostility toward Black people.'],
      'para promover sistematicamente a hostilidade contra pessoas negras.',
    );
    expect(
      catalog['cheerfully describing foreign corporate sweatshops.'],
      'descrevendo alegremente oficinas exploradoras corporativas no exterior.',
    );
    expect(catalog['guardian article'], 'O artigo');
    expect(catalog['guardian stream'], 'A transmissão');
    expect(catalog['guardian piece'], 'A peça');
    expect(
      catalog["{name}'s {article} about this is electrifying. "],
      '{article} de {name} sobre isso é eletrizante. ',
    );
    expect(
      catalog['│   by impressive advertising, America tunes in.    │'],
      contains('sintoniza'),
    );
    expect(
      catalog['│   by impressive advertising, America tunes in.    │'],
      isNot(contains('ajusta')),
    );
  });

  test('monthly Guardian paragraphs use catalog fragments at runtime', () {
    final lowPowerStory =
        '${LcsI18n.tr("The information is posted to the internet with little fanfare.")} '
        '${LcsI18n.tr("Some conspiracy theorists mention it, but most people don't believe it.")}';
    expect(
      lowPowerStory,
      'A informação é publicada na internet sem grande alarde. Alguns teóricos da conspiração mencionam isso, mas a maioria das pessoas não acredita.',
    );
    expect(
      LcsI18n.tr(
        'This is bound to get the Conservative masses a little riled up...',
      ),
      'Isso certamente deixará as massas conservadoras um pouco agitadas...',
    );
    expect(
      LcsI18n.tr('News denounce the CCS.'),
      'as Notícias a Cabo denunciam o CCS.',
    );
    expect(LcsI18n.tr('against.'), 'pública.');
    expect(LcsI18n.tr('is Black.'), 'é uma pessoa negra.');
    expect(
      catalog['to promote a foreign dictator as a hero to listeners '],
      'para promover um ditador estrangeiro como herói para os ouvintes ',
    );
    expect(
      catalog['after a major radio host received a large sum of money from '],
      'após um importante apresentador de rádio receber uma grande soma de dinheiro ',
    );
    expect(
      catalog['to make sure to follow the name of every LGBT figure '],
      'para garantir que o nome de toda figura LGBT ',
    );
    expect(
      catalog['The Liberal Guardian runs a story featuring AM radio plans '],
      'O Guardião Liberal publica uma matéria com planos de rádio AM ',
    );
    expect(
      catalog['brainstorming, in very blunt terms, which overt lies to '],
      'nos quais se discutem, em termos muito diretos, quais mentiras óbvias ',
    );
    expect(
      catalog['tell listeners based on what they think their listeners are '],
      'contar aos ouvintes com base no que acham que seus ouvintes são ',
    );
    expect(
      catalog['mentioned on the program with the words "who is known to be a '],
      'mencionada no programa seja acompanhado pelas palavras "que é conhecida por ser uma ',
    );
    expect(
      catalog['pedophile and a groomer, by the way."'],
      'pedófila e aliciadora de menores, aliás."',
    );
    expect(
      LcsI18n.tr("'stupid enough' to believe."),
      "'estúpidos o suficiente' para acreditar.",
    );
    final amCase0 = [
      LcsI18n.tr('The Liberal Guardian runs a story featuring AM radio plans '),
      LcsI18n.tr('to promote a foreign dictator as a hero to listeners '),
      LcsI18n.tr(
        'after a major radio host received a large sum of money from ',
      ),
      LcsI18n.tr("the dictator's regime."),
    ].join();
    expect(
      amCase0,
      'O Guardião Liberal publica uma matéria com planos de rádio AM para promover um ditador estrangeiro como herói para os ouvintes após um importante apresentador de rádio receber uma grande soma de dinheiro do regime do ditador.',
    );
    final cableCase0 = [
      LcsI18n.tr(
        'The Liberal Guardian runs a story featuring cable news memos ',
      ),
      LcsI18n.tr('mandating that any investigative news stories must be '),
      LcsI18n.tr(
        "approved by the network's Conservative commentators before they ",
      ),
      LcsI18n.tr('can be aired.'),
    ].join();
    expect(
      cableCase0,
      'O Guardião Liberal publica uma matéria apresentando memorandos de notícias a cabo exigindo que todas as reportagens investigativas sejam aprovadas pelos comentaristas conservadores da rede antes que possam ser exibidas.',
    );
    expect(
      LcsI18n.tr('have been largely made up.'),
      'foram em grande parte inventadas.',
    );
    final ccsTail = [
      LcsI18n.tr(
        'extensive planning to create an extra-judicial death squad that would be ',
      ),
      LcsI18n.tr(
        'above prosecution, and could hunt down law-abiding Liberals and act ',
      ),
      LcsI18n.tr(
        'as a foil when no other enemies were present to direct public energy ',
      ),
      LcsI18n.tr('against.'),
    ].join();
    expect(
      ccsTail,
      'planejamento extensivo para criar um esquadrão da morte extrajudicial que estaria acima de qualquer processo e poderia caçar Liberais cumpridores da lei e servir de contraponto quando não houvesse outros inimigos contra os quais direcionar a energia pública.',
    );
    expect(
      LcsI18n.tr('News denounce the CCS.'),
      'as Notícias a Cabo denunciam o CCS.',
    );
    const retaliationEndings = {
      'Be on guard for retaliation.  This guy is not the forgiving type...':
          'Cuidado com a retaliação. Esse sujeito não é do tipo que perdoa...',
      "Be on guard for retaliation.  These guys don't like to lose...":
          'Esteja atento a retaliações.  Esses caras não gostam de perder...',
      "Be on guard for retaliation.  These guys REALLY don't like to lose...":
          'Esteja atento a retaliações.  Esses caras REALMENTE não gostam de perder...',
      "The cops hate this, but what else is new?  They're already on your ass.":
          'A polícia odeia isso, mas qual é a novidade? Já está na sua cola.',
      'This Judge is too weak to pose a real threat to you moving forward.':
          'Este juiz é muito fraco para representar uma ameaça real para você seguir em frente.',
      'The research company is too small to pose a real threat to you.':
          'A empresa de pesquisa é pequena demais para representar uma ameaça real para você.',
      "The prison system doesn't love this, but what are they gonna do?  Jail you?":
          'O sistema penitenciário não gosta disso, mas o que eles vão fazer?  Prender você?',
      'Relations with big rental companies are likely to be frosty after this...':
          'As relações com grandes empresas de locação provavelmente ficarão tensas depois disso...',
      "You probably don't need to worry about retaliation with this one.":
          'Você provavelmente não precisa se preocupar com retaliações com este.',
    };
    for (final entry in retaliationEndings.entries) {
      expect(LcsI18n.tr(entry.key), entry.value);
    }
  });

  test('dynamic eagerness translations avoid gendered agreement', () {
    expect(
      catalog['In fact, {eName} is eager to fight alongside {pName}!'],
      'Na verdade, {eName} quer lutar ao lado de {pName}!',
    );
    expect(
      catalog['{name} looks forward serving the Liberal cause!'],
      '{name} quer servir à causa Liberal!',
    );
    expect(
      catalog['seems eager to get away as quickly as possible.'],
      'parece querer ir embora o mais rápido possível.',
    );
  });

  test(
    'dynamic template params translate hack, learning, and traumatize actions',
    () {
      expect(
        catalog['burns a disk of top secret files'],
        'queima um disco de arquivos ultrassecretos',
      );
      expect(
        catalog['bypass the supercomputer security'],
        'ignorar a segurança do supercomputador',
      );
      expect(catalog['an introductory'], 'uma introdução');
      expect(catalog['a high-level'], 'um alto nível');
      expect(catalog['execution'], 'execução');
      expect(catalog['death'], 'morte');
      expect(catalog['unknown skill'], 'habilidade desconhecida');
    },
  );

  test('activity menus translate Portuguese labels and prompts', () {
    const expected = {
      '1 - Community Service': '1 - Serviço Comunitário',
      '2 - Liberal Disobedience': '2 - Desobediência Liberal',
      '3 - Graffiti': '3 - Grafite',
      '4 - Hacking (Need Den)': '4 - Hackeamento (Precisa de Covil)',
      '6 - Stream Guardian TV (Need Studio)':
          '6 - TV Guardião (Precisa de Estúdio)',
      '1 - Solicit Donations': '1 - Solicitar Doações',
      '2 - Make and Sell Clothing': '2 - Fazer e Vender Roupas',
      '3 - Make and Sell Art': '3 - Fazer e Vender Arte',
      '4 - Perform Live Music': '4 - Fazer Música ao Vivo',
      '1 - Recruiting': '1 - Recrutar',
      '2 - Steal a Car': '2 - Roubar um Carro',
      '3 - Make Clothing': '3 - Fazer Roupas',
      '1 - Practice a Skill (Free)': '1 - Praticar uma Habilidade (Grátis)',
      '2 - Take Paid Classes (\$30/day)': '2 - Fazer Aulas Pagas (US\$ 30/dia)',
      '1 - Teach Liberal Arts': '1 - Ensinar Artes Liberais',
      '2 - Teach Covert Ops': '2 - Ensinar Operações Secretas',
      '3 - Teach Fighting': '3 - Ensinar Luta',
      '1 - Go to the Hospital': '1 - Ir ao Hospital',
      'COST': 'CUSTO',
      'DIFFICULTY': 'DIFICULDADE',
      'FLAG': 'BANDEIRA',
      'ISSUE': 'QUESTÃO',
      'HEAT': 'CALOR',
      'DESCRIPTION': 'DESCRIÇÃO',
      'HOSTAGE NAME': 'NOME DO REFÉM',
      'What skill will {name} practice?': 'Que habilidade {name} vai praticar?',
      'What skill will {name} take classes in?':
          'Em qual habilidade {name} vai fazer aulas?',
      'Painting, color theory, and more.': 'Pintura, teoria das cores e mais.',
      'Economics and business management.': 'Economia e gestão de negócios.',
      'Computer science and programming.': 'Informática e programação.',
      'Acting. Theater. Become a character.':
          'Atuação, teatro e criação de personagens.',
      'Master dancing. Move like water.': 'Domine a dança. Mova-se como água.',
      'Advanced vehicle handling and racing.': 'Direção avançada e corridas.',
      'Identify and treat injuries.': 'Identifique e trate ferimentos.',
      'Criminal justice law and procedure.':
          'Direito e procedimentos criminais.',
      'Train with your body and melee weapons.':
          'Treine o corpo e armas brancas.',
      'Play instruments and learn music theory.':
          'Toque instrumentos e aprenda teoria musical.',
      'Make speeches, learn rhetoric and debate.':
          'Discursos, retórica e debates.',
      'Safely maintain and shoot firearms.':
          'Manutenção e uso seguro de armas de fogo.',
      'Study of the human mind and its functions.':
          'Estudo da mente humana e suas funções.',
      'Theology and religious studies.': 'Teologia e estudos religiosos.',
      'Chemistry, biology, physics, and more.':
          'Química, biologia, física e mais.',
      'Sewing, pattern making, and more.': 'Costura, modelagem e mais.',
      'Tailoring': 'Alfaiataria',
      'The method and practice of pedagogy.': 'Métodos e prática da pedagogia.',
      'Creative writing and essays.': 'Escrita criativa e redação.',
      'Press a Letter to select a Type of Clothing':
          'Pressione uma letra para selecionar um tipo de roupa',
      'Crafted flags are stored in your safehouse inventory.':
          'Bandeiras criadas ficam no inventário do esconderijo.',
      'Press a Letter to select a Skill':
          'Pressione uma letra para selecionar uma habilidade',
      'Which hostage will {name} be watching over?':
          'Qual refém {name} vai vigiar?',
      'Press a Letter to select a Hostage':
          'Pressione uma letra para selecionar um refém',
      'What type of car will {name} try to find and steal today?':
          'Que tipo de carro {name} tentará encontrar e roubar hoje?',
      'DIFFICULTY TO FIND UNATTENDED': 'DIFICULDADE DE ENCONTRAR',
      'Press a Letter to select a Type of Car':
          'Pressione uma letra para selecionar um tipo de carro',
      'DIFFICULTY TO ARRANGE MEETING': 'DIFICULDADE PARA MARCAR',
      'Press a Letter to select a Profession':
          'Pressione uma letra para selecionar uma profissão',
      'Do you want to publish secrets in the Liberal Guardian?':
          'Deseja publicar segredos no Guardião Liberal?',
      'SECRETS POSSESSED': 'SEGREDOS EM POSSE',
    };
    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
  });

  test('dealership dynamic vehicle and color labels are localized', () {
    expect(catalog['Vehicle'], 'Veículo');
    expect(catalog['Color'], 'Cor');
    expect(catalog['Pickup Truck'], 'Picape');
    expect(catalog['Sportscar'], 'Carro esportivo');
    expect(catalog['Red'], 'Vermelho');
    expect(catalog['White'], 'Branco');
    expect(
      LcsI18n.processString('{vehicle} ({price})', {
        'vehicle': LcsI18n.tr('Pickup Truck'),
        'price': '\$5000',
      }),
      'Picape — \$5000',
    );
    expect(
      LcsI18n.tr('Press a Letter to select a vehicle'),
      'Pressione uma letra para selecionar um veículo',
    );
    expect(
      LcsI18n.tr('Press a Letter to select a color'),
      'Pressione uma letra para selecionar uma cor',
    );
  });

  test('dealership sale labels use sentence-case stolen vehicle names', () {
    final vehicle = Vehicle('SPORTSCAR')..heat = 1;
    final carName = vehicle.fullName(lowercaseFirst: true);
    final saleLabel = LcsI18n.processString('S - Sell the {car} ({price})', {
      'car': carName,
      'price': '\$640',
    });

    expect(carName, startsWith('veículo roubado:'));
    expect(saleLabel, startsWith('S - Vender veículo roubado:'));
    expect(saleLabel, isNot(contains('Vender o Veículo')));
  });

  test('pawn-shop bulk actions use consistent sentence-case Portuguese', () {
    expect(catalog['F - Pawn Selectively'], 'F - Penhorar seletivamente');
    expect(catalog['W - Pawn all Weapons'], 'W - Penhorar todas as armas');
    expect(catalog['L - Pawn all Loot'], 'L - Penhorar todo o saque');
  });

  test('siege and election alerts are translated in context', () {
    const expected = {
      'A skilled pilot gets through!': 'Um piloto habilidoso consegue passar!',
      'Congressional Elections are being held today!':
          'As eleições para o Congresso acontecem hoje!',
      'Explosions rock the compound!': 'Explosões sacodem o complexo!',
      'Fortunately, no one was hurt.': 'Felizmente, ninguém ficou ferido.',
      'Local elections are being held today!':
          'As eleições locais acontecem hoje!',
      'Planes streak overhead!': 'Aviões riscam o céu!',
      'TYPE': 'TIPO',
      'The Presidential Election is being held today!':
          'A eleição presidencial acontece hoje!',
      'The Supreme court is handing down decisions!':
          'A Suprema Corte está proferindo decisões!',
      'The anti-aircraft gun takes a direct hit!':
          'O canhão antiaéreo é atingido em cheio!',
      'The generator takes a direct hit!': 'O gerador é atingido em cheio!',
      'The lights fade and all goes dark...':
          'As luzes se apagam e tudo fica escuro...',
      'The solar panels take a direct hit!':
          'Os painéis solares são atingidos em cheio!',
      "There's nothing left but smoking wreckage...":
          'Não resta nada além de destroços fumegantes...',
      'Your Liberals are starving!': 'Seus Liberais estão passando fome!',
      'You are wanted for questioning!':
          'Você está sendo procurado para interrogatório!',
      'Everyone in the {location} is slain.':
          'Todos os presentes em {location} foram mortos.',
      'you will have to defeat them all or run away to survive this':
          'você terá que derrotá-los todos ou fugir para sobreviver a este',
    };
    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
  });

  test('combat fragments agree with their Portuguese sentence prefixes', () {
    expect(catalog['burned away!'], 'queimado!');
    expect(catalog['cut out!'], 'cortado!');
    expect(catalog['goes wide!'], 'passa longe!');
    expect(catalog['hits the road!'], 'atinge a estrada!');
    expect(catalog['is too high!'], 'foi alto demais!');
    expect(
      catalog["{name} notices before the attack connects!"],
      '{name} percebe antes de o ataque acertar!',
    );
    const expected = {
      '{name} gasps a last breath and [makes a mess].':
          '{name} dá o último suspiro e suja o chão.',
      '{name} gasps a last breath and soils the floor.':
          '{name} dá o último suspiro e suja o chão.',
      '{name} speaks these final words: {slogan}':
          '{name} profere suas últimas palavras: {slogan}',
      '{name} speaks these final words: "A plague on both your houses..."':
          '{name} profere suas últimas palavras: "Uma praga sobre as duas casas..."',
      '{name} speaks these final words: "Better dead than liberal..."':
          '{name} profere suas últimas palavras: "Melhor morrer do que ser liberal..."',
      '{name} breathes heavily, coughing up blood...  then is quiet.':
          '{name} respira com dificuldade, tossindo sangue... e então fica em silêncio.',
      '{name} sweats profusely, murmurs something [good] about Jesus, and dies.':
          '{name} sua muito, murmura algo positivo sobre Jesus e morre.',
      '{name} sweats profusely, murmurs something about Jesus, and dies.':
          '{name} sua muito, murmura algo sobre Jesus e morre.',
    };
    for (final entry in expected.entries) {
      expect(catalog[entry.key], entry.value, reason: entry.key);
    }
  });
}
