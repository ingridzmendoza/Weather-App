import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
//import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_scaffold.dart';

class AgregarCiudadesPage extends StatefulWidget {
  const AgregarCiudadesPage({super.key});
  @override
  State<AgregarCiudadesPage> createState() => _AgregarCiudadesPageState();
}

class _AgregarCiudadesPageState extends State<AgregarCiudadesPage> {
  final TextEditingController _cityController = TextEditingController();
  final MapController _mapController = MapController();
  List ciudadData = [];
  double dLat = 29.0948207;
  double dLon = -110.9692202;
  double selectedLat = 29.0948207;
  double selectedLon = -110.9692202;
  int? selectedIndex;
  Future<List<Map<String, dynamic>>> ciudadesGuardadas = Future<List<Map<String, dynamic>>>.value([]);

  @override
  void initState() {
    super.initState();
    ciudadesGuardadas = _ciudadesGuardadas();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);

  return AppScaffold(
    title: "Agregar Ciudades",
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado con ícono y texto
            Row(
              children: [
                Icon(Icons.location_city, size: 30, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  "Agregar nuevas ciudades",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tarjeta de búsqueda
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Buscar ciudad", style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _cityController,
                      style: const TextStyle(color: Colors.black87), // <-- texto que el usuario escribe
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search, color: Colors.black54),
                        hintText: 'Ejemplo: Hermosillo, Sonora',
                        hintStyle: const TextStyle(color: Colors.black54), // <-- texto del hint
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.search),
                        label: const Text("Buscar"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final ciudad = _cityController.text;
                          if (ciudad.isNotEmpty) {
                            final resultados = await _buscarCiudad(ciudad);
                            if (!mounted) return;
                            setState(() {
                              ciudadData = resultados;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Resultados de búsqueda
            if (ciudadData.isNotEmpty) ...[
              Text("Resultados:", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                height: 180,
                child: ListView.builder(
                  itemCount: ciudadData.length,
                  itemBuilder: (context, index) {
                    final ciudadInfo = ciudadData[index];
                    return ListTile(
                      leading: const Icon(Icons.location_on, color: Colors.black54),
                      title: Text(
                        ciudadInfo['display_name'],
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Lat: ${ciudadInfo['lat']}, Lon: ${ciudadInfo['lon']}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      selected: selectedIndex == index,
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                          _cityController.text = ciudadInfo['display_name'];
                          selectedLat = double.parse(ciudadInfo['lat']);
                          selectedLon = double.parse(ciudadInfo['lon']);
                          _mapController.move(LatLng(selectedLat, selectedLon), 10);
                        });
                      },
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Ciudades guardadas
            Text("Ciudades guardadas", style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: ciudadesGuardadas,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Error ${snapshot.error}');
                  }
                  final data = snapshot.data ?? [];
                  if (data.isEmpty) {
                    return const Center(child: Text('No hay ciudades guardadas.'));
                  }
                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final ciudad = data[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(ciudad['nombre'].toString()),
                          subtitle: Text('Lat: ${ciudad["latitud"]} | Lon: ${ciudad["longitud"]}'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Botón agregar ciudad
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_location_alt),
                label: const Text(
                "Agregar ciudad",
                style: TextStyle(color: Colors.black),
              ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  _agregarCiudad(_cityController.text, selectedLat, selectedLon);
                },
              ),
            ),

            const SizedBox(height: 20),

            // Mapa estilizado
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 300,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(selectedLat, selectedLon),
                    initialZoom: 10,
                    maxZoom: 18,
                    minZoom: 3,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.weather_app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(selectedLat, selectedLon),
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
  
Future<List> _buscarCiudad(String nombreCiudad) async {
  final url =
      'https://nominatim.openstreetmap.org/search?q=$nombreCiudad&format=json&addressdetails=1';

  debugPrint('URL de búsqueda: $url');

  final response = await http.get(
    Uri.parse(url),
    headers: {
  "User-Agent": "WeatherDesktopApp/1.0 (contacto: ingridzmendoza@gmail.com)",
  "Accept-Language": "es",
  "Referer": "https://weather-desktop-app.local"
},
  );

  debugPrint("Status: ${response.statusCode}");

  if (response.statusCode == 200) {
    return json.decode(response.body);
  }

  debugPrint("Error Nominatim: ${response.statusCode}");
  return [];
}

  void _agregarCiudad(String nombre, double lat, double lon) async {
       debugPrint('=== Iniciando _agregarCiudad ===');
       debugPrint('Nombre: $nombre, Lat: $lat, Lon: $lon');
       
       final prefs = await SharedPreferences.getInstance();
       List<String> listaciudadesGuardadas = prefs.getStringList('ciudades') ?? [];
       debugPrint('Ciudades antes de agregar: ${listaciudadesGuardadas.length}');
       
       String ciudadString = json.encode({
         'nombre': nombre,
         'latitud': lat,
         'longitud': lon,
       });
       debugPrint('Ciudad a agregar (JSON): $ciudadString');
       
       listaciudadesGuardadas.add(ciudadString);
       await prefs.setStringList('ciudades', listaciudadesGuardadas);
       debugPrint('Ciudades después de agregar: ${listaciudadesGuardadas.length}');
       
       // Verificamos que se guardó correctamente
       final verificacion = prefs.getStringList('ciudades') ?? [];
       debugPrint('Verificación - Total ciudades guardadas: ${verificacion.length}');
       
       if (!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ciudad agregada: $nombre')),
       );
       // Forzamos la reconstrucción
       setState(() {
          ciudadesGuardadas = _ciudadesGuardadas();
       });
       debugPrint('=== Fin _agregarCiudad ===');
  }
  Future<List<Map<String, dynamic>>> _ciudadesGuardadas() async {
    debugPrint('=== Cargando ciudades guardadas ===');
    final prefs = await SharedPreferences.getInstance();
    final ciudadesString = prefs.getStringList('ciudades') ?? [];
    debugPrint('Total ciudades en SharedPreferences: ${ciudadesString.length}');
    
    if (ciudadesString.isNotEmpty) {
      debugPrint('Primera ciudad: ${ciudadesString.first}');
    }
    
    final resultado = ciudadesString.map((ciudadStr) => json.decode(ciudadStr) as Map<String, dynamic>).toList();
    debugPrint('=== Fin carga ciudades ===');
    return resultado;
  }
  
}