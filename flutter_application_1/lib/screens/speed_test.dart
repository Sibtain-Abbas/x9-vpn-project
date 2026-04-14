import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_internet_speed_test_pro/flutter_internet_speed_test_pro.dart';
import 'package:get/get.dart';
import 'package:ming_cute_icons/ming_cute_icons.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../widgets/button_widget.dart';

class SpeedTestScreen extends StatefulWidget {
  const SpeedTestScreen({Key? key}) : super(key: key);

  @override
  State<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

class _SpeedTestScreenState extends State<SpeedTestScreen> {
  final internetSpeedTest = FlutterInternetSpeedTest()..enableLog();

  bool _testInProgress = false;
  bool _download_test = false;
  double _downloadRate = 0;
  double _uploadRate = 0;
  double _speed = 100;
  String _downloadProgress = '0';
  String _uploadProgress = '0';
  int _downloadCompletionTime = 0;
  int _uploadCompletionTime = 0;
  bool _isServerSelectionInProgress = false;

  String? _ip;
  String? _asn;
  String? _isp;

  String _unitText = 'Mbps';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'speed_test'.tr,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Get.theme.scaffoldBackgroundColor,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: button(
            lable: !_testInProgress ? 'start_test'.tr : 'stop_test'.tr,
            textColor: Colors.white,
            onTap: () async {
              if (!_testInProgress) {
                reset();
                await internetSpeedTest.startTesting(
                  onStarted: () {
                    setState(() => _testInProgress = true);
                  },
                  onCompleted: (TestResult download, TestResult upload) {
                    if (kDebugMode) {
                      print(
                        'the transfer rate ${download.transferRate}, ${upload.transferRate}',
                      );
                    }
                    setState(() {
                      _downloadRate = download.transferRate;
                      _unitText = download.unit == SpeedUnit.kbps
                          ? 'Kbps'
                          : 'Mbps';
                      _downloadProgress = '100';
                      _downloadCompletionTime = download.durationInMillis;
                    });
                    setState(() {
                      _uploadRate = upload.transferRate;
                      _unitText = upload.unit == SpeedUnit.kbps
                          ? 'Kbps'
                          : 'Mbps';
                      _uploadProgress = '100';
                      _uploadCompletionTime = upload.durationInMillis;
                      _testInProgress = false;
                    });
                  },
                  onProgress: (double percent, TestResult data) {
                    if (kDebugMode) {
                      print(
                        'the transfer rate $data.transferRate, the percent $percent',
                      );
                    }
                    setState(() {
                      _unitText = data.unit == SpeedUnit.kbps ? 'Kbps' : 'Mbps';
                      _speed = data.transferRate;

                      if (data.type == TestType.download) {
                        _download_test = false;
                        _downloadRate = data.transferRate;
                        _downloadProgress = percent.toStringAsFixed(2);
                      } else {
                        _download_test = true;
                        _uploadRate = data.transferRate;
                        _uploadProgress = percent.toStringAsFixed(2);
                      }
                    });
                  },
                  onError: (String errorMessage, String speedTestError) {
                    if (kDebugMode) {
                      print(
                        'the errorMessage $errorMessage, the speedTestError $speedTestError',
                      );
                    }
                    reset();
                  },
                  onDefaultServerSelectionInProgress: () {
                    setState(() {
                      _isServerSelectionInProgress = true;
                    });
                  },
                  onDefaultServerSelectionDone: (Client? client) {
                    setState(() {
                      _isServerSelectionInProgress = false;
                      _ip = client?.ip;
                      _asn = client?.asn;
                      _isp = client?.isp;
                    });
                  },
                  onDownloadComplete: (TestResult data) {
                    setState(() {
                      _downloadRate = data.transferRate;
                      _unitText = data.unit == SpeedUnit.kbps ? 'Kbps' : 'Mbps';
                      _downloadCompletionTime = data.durationInMillis;
                    });
                  },
                  onUploadComplete: (TestResult data) {
                    setState(() {
                      _uploadRate = data.transferRate;
                      _unitText = data.unit == SpeedUnit.kbps ? 'Kbps' : 'Mbps';
                      _uploadCompletionTime = data.durationInMillis;
                    });
                  },
                  onCancel: () {
                    reset();
                  },
                );
              } else {
                internetSpeedTest.cancelTest();
              }
            },
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xff3A3A4D),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: [
                            Icon(
                              MingCuteIcons.mgc_arrow_down_circle_line,
                              size: 20,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'download'.tr,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '$_downloadRate',
                              style: const TextStyle(
                                fontSize: 22,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              ' $_unitText',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const VerticalDivider(
                      color: Color(0xff4A4A61),
                      thickness: 2,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: [
                            Icon(
                              MingCuteIcons.mgc_arrow_up_circle_line,
                              size: 20,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'upload'.tr,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '$_uploadRate',
                              style: const TextStyle(
                                fontSize: 22,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              ' $_unitText',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xff3A3A4D),
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: [
                            const Icon(
                              MingCuteIcons.mgc_loading_2_line,
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'progress'.tr + ': $_downloadProgress%',
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const VerticalDivider(
                      color: Color(0xff4A4A61),
                      thickness: 2,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: [
                            const Icon(
                              MingCuteIcons.mgc_loading_2_line,
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'progress'.tr + ': $_uploadProgress%',
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32.0),
            _buildRadialSliderExample(),
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                _isServerSelectionInProgress
                    ? 'selecting_server'.tr
                    : "time".tr +
                          ': ${_ip ?? '--'} | ASP: ${_asn ?? '--'} | ISP: ${_isp ?? '--'}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void reset() {
    setState(() {
      {
        _testInProgress = false;
        _downloadRate = 0;
        _uploadRate = 0;
        _downloadProgress = '0';
        _uploadProgress = '0';
        _unitText = 'Mbps';
        _downloadCompletionTime = 0;
        _uploadCompletionTime = 0;

        _ip = null;
        _asn = null;
        _isp = null;
      }
    });
  }

  Widget _buildRadialSliderExample() {
    return SfRadialGauge(
      axes: <RadialAxis>[
        RadialAxis(
          axisLineStyle: const AxisLineStyle(
            thickness: 0.05,
            color: Color(0xff4A4A61),
            thicknessUnit: GaugeSizeUnit.factor,
            cornerStyle: CornerStyle.bothCurve,
          ),
          showTicks: false,
          showLabels: true,
          showLastLabel: true,
          radiusFactor: 1,
          labelOffset: 20,
          maximum: _speed > 100 ? (_speed * 2) : 100,
          labelsPosition: ElementsPosition.outside,
          pointers: <GaugePointer>[
            RangePointer(
              width: 0.05,
              color: !_download_test ? Colors.amber : Colors.white,
              cornerStyle: CornerStyle.bothCurve,
              enableAnimation: false,
              value: !_download_test ? _downloadRate : _uploadRate,
              enableDragging: true,
              sizeUnit: GaugeSizeUnit.factor,
            ),
            if (_testInProgress)
              MarkerPointer(
                value: !_download_test ? _downloadRate : _uploadRate,
                color: !_download_test ? Colors.amber : Colors.white,
                markerHeight: 25,
                markerWidth: 25,
                markerType: MarkerType.circle,
              ),
          ],
          annotations: <GaugeAnnotation>[
            GaugeAnnotation(
              widget: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(!_download_test ? 'download'.tr : 'upload'.tr),
                  Text(
                    !_download_test
                        ? _downloadRate.toString()
                        : _uploadRate.toString(),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: _testInProgress ? Colors.white : Color(0xFFA1A1AC),
                    ),
                  ),
                  Text(
                    _unitText,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA1A1AC),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
