import 'package:shared_preferences/shared_preferences.dart';


//////////////////////////////////////////WEIGHT CONTROL//////////////////////////////////////////

// DEFAULT WEIGHT UNIT
String weightUnit = 'lb';


//////////////////////////////////////////LOAD SAVED WEIGHT UNIT//////////////////////////////////////////
Future<void> loadWeightUnit() async {

  final prefs = await SharedPreferences.getInstance();

  final savedUnit = prefs.getString('weightUnit');

  // LOAD SAVED UNIT OR DEFAULT TO POUNDS
  if (savedUnit == 'lb' ||
      savedUnit == 'kg' ||
      savedUnit == 'g') {

    weightUnit = savedUnit!;

  } else {

    weightUnit = 'lb';
  }
}


//////////////////////////////////////////SAVE SELECTED WEIGHT UNIT//////////////////////////////////////////
Future<void> setWeightUnit(String newUnit) async {

  // CHANGE WEIGHT UNIT IMMEDIATELY
  weightUnit = newUnit;

  // SAVE USER'S SELECTION
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(
    'weightUnit',
    newUnit,
  );
}


//////////////////////////////////////////CONVERT ENTERED WEIGHT TO POUNDS//////////////////////////////////////////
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


//////////////////////////////////////////CONVERT STORED POUNDS TO SELECTED UNIT//////////////////////////////////////////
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


//////////////////////////////////////////FORMAT WEIGHT WITH SELECTED UNIT//////////////////////////////////////////
String displayWeight(double weightLb) {
  final convertedWeight = convertWeight(weightLb);

  final decimalPlaces = weightUnit == 'g' ? 0 : 1;

  return '${convertedWeight.toStringAsFixed(decimalPlaces)} $weightUnit';
}