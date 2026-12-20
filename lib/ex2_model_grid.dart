import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String apiUrl =
    'https://api.data.gov.my/weather/forecast?contains=Terengganu@location__location_name';

// ---------- The data model ----------
class Forecast {
  final String locationName;
  final String date;
  final String summary;
  final String morning;
  final String afternoon;
  final String night;
  final int minTemp;
  final int maxTemp;

  Forecast({
    required this.locationName,
    required this.date,
    required this.summary,
    required this.morning,
    required this.afternoon,
    required this.night,
    required this.minTemp,
    required this.maxTemp,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      locationName: json['location']['location_name'],
      // Task 5
      // TODO 1: Read the remaining values from the JSON keys
      date: json['date'],
      summary: json['summary_forecast'],
      morning: json['morning_forecast'],
      afternoon: json['afternoon_forecast'],
      night: json['night_forecast'],
      minTemp: (json['min_temp'] as num).toInt(),
      maxTemp: (json['max_temp'] as num).toInt(),
    );
  }
}

// ---------- Fetch and convert to List<Forecast> ----------
Future<List<Forecast>> fetchForecast() async {
  final response = await http.get(Uri.parse(apiUrl));
  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    // Task 6
    // TODO 2: Convert every item into a Forecast object
    return data.map((item) => Forecast.fromJson(item)).toList();
  } else {
    throw Exception('Failed to load forecast');
  }
}

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ForecastGridPage(),
  ));
}

class ForecastGridPage extends StatelessWidget {
  const ForecastGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zikry Zuhairi S76229')), // your matric no. + short name
      body: FutureBuilder<List<Forecast>>(
        future: fetchForecast(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          List<Forecast> forecasts = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            // Task 7
            // TODO 3: Set the number of items and 2 columns
            itemCount: forecasts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              Forecast f = forecasts[index];
              return Card(
                child: InkWell(
                  onTap: () {
                    // Task 8
                    // TODO 4: Show a SnackBar with the morning,
                    // afternoon and night forecast of f
                    ScaffoldMessenger.of(context).hideCurrentSnackBar(); //eliminate ongoing snackbar if other card being tap
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Morning: ${f.morning}\nAfternoon: ${f.afternoon}\nNight: ${f.night}',
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wb_sunny,
                          size: 32,
                          color: Colors.orange,
                        ),
                        Text(
                          f.locationName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(f.date),
                        Text(
                          f.summary,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text('${f.minTemp}-${f.maxTemp}°C'),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
