class OfflineLexicon {
  OfflineLexicon._();

  static const Map<String, String> _definitions = <String, String>{
    'PLANET': 'A large natural object that travels around a star. Earth is the planet we call home.',
    'PLANE': 'A flat surface, or an aircraft that travels through the air.',
    'PLANT': 'A living thing that usually grows in soil and makes its own food using sunlight.',
    'PANEL': 'A flat section that forms part of a larger surface or control board.',
    'PLATE': 'A flat dish used for serving food; also a flat piece of metal or other material.',
    'STREAM': 'A small, flowing body of water. The word can also mean a continuous flow of something.',
    'MASTER': 'A person with great skill or knowledge in a particular area.',
    'SMART': 'Showing quick intelligence, good judgment or practical skill.',
    'ORANGE': 'A citrus fruit with a bright orange peel; also the colour of that fruit.',
    'ORGAN': 'A part of the body with a specific function, such as the heart; also a musical instrument.',
    'DANGER': 'The possibility that harm, injury or loss may happen.',
    'GARDEN': 'A piece of land where flowers, fruit or vegetables are grown.',
    'SILENT': 'Making little or no sound; quiet.',
    'LISTEN': 'To give attention to a sound or to what someone is saying.',
    'ENLIST': 'To join or obtain help, support or participation.',
    'CASTLE': 'A large fortified building, often associated with medieval times.',
    'SCALE': 'A set of ordered marks used to measure something, or the size of something relative to a whole.',
    'SLATE': 'A fine-grained rock that splits into thin sheets; also a list of candidates or planned events.',
    'FLOWER': 'The seed-producing part of a plant, often colourful and fragrant.',
    'LOWER': 'To move something down or to a smaller level.',
    'RESCUE': 'To save someone or something from danger or a difficult situation.',
    'SECURE': 'Safe from danger, loss or unauthorized access; firmly fixed in place.',
    'BRIGHT': 'Giving out or reflecting much light; also intelligent or cheerful.',
    'RIGHT': 'Correct or appropriate; also the direction opposite to left.',
    'BIRTH': 'The beginning of a person or animal’s life.',
    'CREDIT': 'Recognition for an achievement, or an arrangement to borrow money and repay later.',
    'POINTER': 'A useful tip or piece of advice; also a device that indicates a position.',
    'TRIANGLE': 'A flat shape with three straight sides and three angles.',
    'INTEGRAL': 'Essential to make something complete; forming a necessary part of a whole.',
  };

  static String? explain(String rawWord) => _definitions[rawWord.trim().toUpperCase()];
}
