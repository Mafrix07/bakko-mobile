enum ExploreSort {
  near('Près de moi'),
  cashback('Meilleur cashback'),
  rating('Mieux notés');

  const ExploreSort(this.label);
  final String label;
}

/// Sans accents ni majuscules : « Bè » se trouve en tapant « be ».
String searchable(String s) {
  const from = 'àâäáãéèêëíìîïóòôöõúùûüçñ';
  const to = 'aaaaaeeeeiiiiooooouuuucn';
  return s.toLowerCase().split('').map((c) {
    final i = from.indexOf(c);
    return i < 0 ? c : to[i];
  }).join();
}
