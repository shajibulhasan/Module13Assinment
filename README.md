This single-file Flutter app implements a BMI Calculator that accepts weight and height in multiple units,
converts them correctly, calculates BMI and displays the result with the proper category and color.

Included in this file:
- main.dart: The complete Flutter app.

BMI formula & conversions used
------------------------------
- BMI (metric): BMI = weight_kg / (height_m * height_m)
- Pounds to kilograms: kg = lb * 0.45359237
- Centimeters to meters: m = cm / 100
- Feet + inches to meters: m = (feet * 12 + inches) * 0.0254

Category → Color mapping
------------------------
- Underweight (< 18.5) → Blue
- Normal (18.5 – 24.9) → Green
- Overweight (25.0 – 29.9) → Orange
- Obese (≥ 30.0) → Red

How to run the app
------------------
1. Create a new Flutter project or open an existing one.
2. Replace lib/main.dart with this file's contents.
3. Run `flutter pub get` then `flutter run` (or use your IDE).

Tested conversions and expected outputs (rounded to 1 decimal):
- 70 kg, 170 cm → BMI ≈ 24.2 (Normal — Green)
- 155 lb, 5'7" → BMI ≈ 24.3 (Normal — Green)
- 95 kg, 165 cm → BMI ≈ 34.9 (Obese — Red)