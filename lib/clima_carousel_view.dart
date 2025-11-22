import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_icons/weather_icons.dart';


class ClimaCarouselView extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> ciudadesGuardadas;
  final Function(Map<String, dynamic>) actualizaClima;
  const ClimaCarouselView({
    Key? key,
    required this.ciudadesGuardadas,
    required this.actualizaClima,
  }) : super(key: key);
  @override
  State<ClimaCarouselView> createState() => _ClimaCarouselViewState();
}
class _ClimaCarouselViewState extends State<ClimaCarouselView> {
  int _currentIndex = 0; // Índice de la página actual en el PageView

  // Mapa de íconos del clima
  IconData _obtenerIconoClima(int simbolo) {
    switch (simbolo) {
      case 0:
        return WeatherIcons.na;

      case 1:
        return WeatherIcons.day_sunny;
      case 2:
        return WeatherIcons.day_sunny_overcast;
      case 3:
        return WeatherIcons.day_cloudy;
      case 4:
        return WeatherIcons.cloud;

      case 5:
        return WeatherIcons.rain;
      case 6:
        return WeatherIcons.showers;
      case 7:
        return WeatherIcons.storm_showers;
      case 8:
        return WeatherIcons.thunderstorm;

      case 9:
        return WeatherIcons.fog;

      case 10:
        return WeatherIcons.strong_wind;

      case 11:
        return WeatherIcons.snow;
      case 12:
        return WeatherIcons.snowflake_cold;

      case 101:
        return WeatherIcons.night_clear;
      case 102:
        return WeatherIcons.night_alt_partly_cloudy;
      case 103:
        return WeatherIcons.night_partly_cloudy;
      case 104:
        return WeatherIcons.night_cloudy;

      case 105:
        return WeatherIcons.night_alt_rain;
      case 106:
        return WeatherIcons.night_alt_showers;
      case 107:
        return WeatherIcons.night_alt_storm_showers;

      default:
        return WeatherIcons.na;
    }
  }

  String _obtenerDescripcionClima(int simbolo) {
    switch (simbolo) {
      case 0:
        return 'Sin datos';

      case 1:
        return 'Despejado';
      case 2:
        return 'Mayormente despejado';
      case 3:
        return 'Parcialmente nublado';
      case 4:
        return 'Nublado';

      case 5:
        return 'Lluvia';
      case 6:
        return 'Llovizna';
      case 7:
        return 'Chubascos fuertes';
      case 8:
        return 'Tormenta eléctrica';

      case 9:
        return 'Neblina';

      case 10:
        return 'Vientos fuertes';

      case 11:
        return 'Nevando'; 
      case 12:
        return 'Temperaturas muy frías';

      case 101:
        return 'Despejado (noche)';
      case 102:
        return 'Mayormente despejado (noche)';
      case 103:
        return 'Parcialmente nublado (noche)';
      case 104:
        return 'Nublado (noche)';

      case 105:
        return 'Lluvia (noche)';
      case 106:
        return 'Llovizna (noche)';
      case 107:
        return 'Tormenta eléctrica (noche)';

      default:
        return 'Desconocido';
    }
  }

  String  _formatearHora(String? timestamp) {
      if (timestamp == null || timestamp.isEmpty) return 'Desconocido';
      try {
        final fecha = DateTime.parse(timestamp);
        return DateFormat('HH:mm').format(fecha.toLocal());
      } catch (e) {
        return 'Desconocido';
      }
    }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: widget.ciudadesGuardadas,
      builder: (context, snapshot) {
        // Mostrar 'Loading' mientras se cargan los datos
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.deepPurple, Colors.deepPurple],
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }
        // Manejar errores
        if (snapshot.hasError) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.deepPurple, Colors.deepPurple],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 50),
                  const SizedBox(height: 10),
                  Text('Error al cargar ciudades: ${snapshot.error}',
                      style: const TextStyle(color: Colors.white)
                    ),
                    const SizedBox(height:10),
                    Text(
                      snapshot.error.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          );
        }
        // Acceder a la lista de ciudades
        final ciudades = snapshot.data ?? [];
        if (ciudades.isEmpty) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.deepPurple, Colors.deepPurple],
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    color: Colors.white,
                    size: 60,
                  ),
                  SizedBox(height: 20,),
                  Text(
                    'No hay ciudades guardadas',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
          );
        }
        // Mostrar el Carousel de ciudades
        return _buildCarousel(ciudades);
      },
    );
  }

Widget _buildCarousel(List<Map<String, dynamic>> ciudades) {
  return Stack(
    children: [
      // CarouselView aquí
      CarouselView(
        itemExtent: MediaQuery.of(context).size.width,
        shrinkExtent: MediaQuery.of(context).size.width,
        onTap: (index) {
          widget.actualizaClima(ciudades[index]);
        },
        children: List.generate(
          ciudades.length,
          (index) {
            final ciudad = ciudades[index];
            return _buildCiudadCard(ciudad);
          },
        ),
      ),
      Positioned(
        top:50,
        right:20,
        child: IconButton(
          icon: Icon(Icons.refresh, color: Colors.white,),
          onPressed: () {
            if (_currentIndex < ciudades.length) {
              widget.actualizaClima(ciudades[_currentIndex]);
            }
          },
        ),
      ),

      Positioned(
        bottom: 40,
        right: 20,
        child: ElevatedButton(
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.clear();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Cache Borrado")),
            );

            setState(() {}); // Refresh UI if needed
          },
          child: Text("Borrar Cache"),
        ),
      ),
    ]
  ); // Implementación del carrusel aquí
}
Widget _buildCiudadCard(Map<String, dynamic> ciudad) {
  final temperatura = ciudad['temperatura'] ?? 0.0;
  final simoboloClima = ciudad['simbolo_clima'] ?? 0;
  final velocidadViento = ciudad['velocidad_viento'] ?? 0.0;
  final nombre = ciudad['nombre'] ?? 'Desconocido';
  final ultimaActualizacion = ciudad['ultima_actualizacion'] ?? '';
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.deepPurple, Colors.deepPurple],
      ),
    ),
    child: SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Nombre de la ciudad
            Text(
              nombre,
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
            const SizedBox(height: 10),
            // Icono del clima
            Icon(
              _obtenerIconoClima(simoboloClima),
              color: Colors.white,
              size: 120,
            ),
            const SizedBox(height: 10),
            // Temperatura
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${temperatura.toStringAsFixed(1)}',
                  style: TextStyle(color: Colors.white, fontSize: 80, fontWeight: FontWeight.w200),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '°C',
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w300),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Descripción del clima
            Text(
              _obtenerDescripcionClima(simoboloClima),
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 5),
            // Información adicional (viento, última actualización)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoItem(
                    Icons.air,
                    '${velocidadViento.toStringAsFixed(1)} m/s','Viento',
                  ),
                  _buildInfoItem(
                    Icons.access_time,
                    _formatearHora(ultimaActualizacion),
                    'Última actualización',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            
          ],
        ),
      ),
    ),
  );
}
Widget _buildInfoItem(IconData icon, String value, String label) {
  return Column(
    children: [
      Icon(icon, color: Colors.white70, size: 28),
      const SizedBox(height: 8),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white, 
          fontSize: 18,
          fontWeight: FontWeight.w500,
          ),

      ),
      Text(
        label,
        style: const TextStyle(
          color: Colors.white60, 
          fontSize: 14),
          
      ),
    ],
  );
}
}