const billProvidersByCategory = <String, List<String>>{
  'Electricity': ['IESCO', 'LESCO', 'PESCO', 'FESCO', 'MEPCO', 'K-Electric'],
  'Gas': ['SNGPL', 'SSGC'],
  'Water': ['WASA', 'Local water authority'],
  'Internet': ['PTCL', 'Nayatel', 'StormFiber'],
  'Mobile': ['Jazz', 'Zong', 'Ufone', 'Telenor'],
  'Education Fee': ['School', 'University'],
  'Other': [],
};

String billCategoryForProvider(String provider) {
  if (billProvidersByCategory.containsKey(provider)) return provider;
  for (final entry in billProvidersByCategory.entries) {
    if (entry.value.any(
      (value) => value.toLowerCase() == provider.toLowerCase(),
    )) {
      return entry.key;
    }
  }
  return 'Other';
}

