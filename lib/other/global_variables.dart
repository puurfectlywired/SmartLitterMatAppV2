//////////////////////////////////////////WEIGHT CONTROL//////////////////////////////////////////

// DEFAULT WEIGHT UNIT
String weightUnit = 'lb';

// CONVERT ENTERED WEIGHT TO POUNDS FOR STORAGE
double storeWeight(double enteredWeight) {
  if (weightUnit == 'kg') {
    return enteredWeight * 2.20462;
  }
  else if (weightUnit == 'g') {
    return enteredWeight / 453.59237;
  }
  else {
    return enteredWeight;
  }
}

// CONVERT STORED POUNDS TO SELECTED UNIT
double convertWeight(double weightLb) {
  if (weightUnit == 'kg') {
    return weightLb / 2.20462;
  }
  else if (weightUnit == 'g') {
    return weightLb * 453.59237;
  }
  else {
    return weightLb;
  }
}

// FORMAT WEIGHT WITH SELECTED UNIT
String displayWeight(double weightLb) {
  final convertedWeight = convertWeight(weightLb);

  final decimalPlaces = weightUnit == 'g' ? 0 : 1;

  return '${convertedWeight.toStringAsFixed(decimalPlaces)} $weightUnit';
}