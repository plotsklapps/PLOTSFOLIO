import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/state/alkmaar_weather.dart';
import 'package:signals/signals_flutter.dart';

/// Authentic iOS 26 Weather widget locked to Alkmaar, The Netherlands.
class AlkmaarWeatherWidget extends SignalWidget {
  const AlkmaarWeatherWidget({
    required this.onTap,
    super.key,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AlkmaarWeather weather = sAlkmaarWeather.value;
    final int temp = weather.temperature.round();
    final int maxT = weather.tempMax.round();
    final int minT = weather.tempMin.round();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: LiquidGlass(
          borderRadius: 24,
          blurSigma: 20,
          borderOpacity: 0.30,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xD959759E),
              Color(0xD96D7994),
              Color(0xD99E908F),
            ],
            stops: <double>[0, 0.58, 1],
          ),
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Text(
                    'Alkmaar',
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.location_fill,
                    size: 10.5,
                    color: Color(0xE6FFFFFF),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                '$temp°',
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 42,
                  fontWeight: FontWeight.w300,
                  height: 1.02,
                  letterSpacing: -1.5,
                ),
              ),
              const Spacer(),
              Icon(
                weather.icon,
                size: 16,
                color: const Color(0xF2FFFFFF),
              ),
              const SizedBox(height: 2),
              Text(
                weather.conditionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xF2FFFFFF),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Max:$maxT° Min:$minT°',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
