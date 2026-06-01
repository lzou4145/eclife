import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/app_color.dart';

class AsyncCityPicker extends StatefulWidget {
  const AsyncCityPicker({Key? key}) : super(key: key);

  @override
  State<AsyncCityPicker> createState() => _AsyncCityPickerState();
}

class _AsyncCityPickerState extends State<AsyncCityPicker> {
  // 数据列表
  List<PickerItem> provinces = [];
  List<PickerItem> cities = [];
  List<PickerItem> districts = [];

  // 加载状态
  bool provincesLoading = false;
  bool citiesLoading = false;
  bool districtsLoading = false;

  // 是否已加载过省份（避免重复请求）
  bool _hasLoadedProvinces = false;

  // 当前选中的值
  PickerItem? selectedProvince;
  PickerItem? selectedCity;
  PickerItem? selectedDistrict;

  // 加载省份
  Future<void> _loadProvinces() async {
    if (_hasLoadedProvinces) return;

    setState(() {
      provincesLoading = true;
    });

    // 模拟网络请求
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      provinces = [
        PickerItem(id: '1', name: '广东省'),
        PickerItem(id: '2', name: '江苏省'),
        PickerItem(id: '3', name: '浙江省'),
      ];
      provincesLoading = false;
      _hasLoadedProvinces = true;

      if (provinces.isNotEmpty && selectedProvince == null) {
        selectedProvince = provinces[0];
      }
    });
  }

  // 加载城市
  Future<void> _loadCities(String provinceId) async {
    setState(() {
      citiesLoading = true;
      cities = [];
      districts = [];
      selectedCity = null;
      selectedDistrict = null;
    });

    await Future.delayed(Duration(seconds: 1));

    Map<String, List<PickerItem>> cityMap = {
      '1': [
        PickerItem(id: '11', name: '深圳市'),
        PickerItem(id: '12', name: '广州市'),
        PickerItem(id: '13', name: '珠海市'),
      ],
      '2': [
        PickerItem(id: '21', name: '南京市'),
        PickerItem(id: '22', name: '苏州市'),
        PickerItem(id: '23', name: '无锡市'),
      ],
      '3': [
        PickerItem(id: '31', name: '杭州市'),
        PickerItem(id: '32', name: '宁波市'),
        PickerItem(id: '33', name: '温州市'),
      ],
    };

    setState(() {
      cities = cityMap[provinceId] ?? [];
      citiesLoading = false;

      if (cities.isNotEmpty && selectedCity == null) {
        selectedCity = cities[0];
        _loadDistricts(selectedCity!.id);
      }
    });
  }

  // 加载区县
  Future<void> _loadDistricts(String cityId) async {
    setState(() {
      districtsLoading = true;
      districts = [];
      selectedDistrict = null;
    });

    await Future.delayed(Duration(seconds: 1));

    Map<String, List<PickerItem>> districtMap = {
      '11': [
        PickerItem(id: '111', name: '南山区'),
        PickerItem(id: '112', name: '福田区'),
        PickerItem(id: '113', name: '罗湖区'),
      ],
      '12': [
        PickerItem(id: '121', name: '天河区'),
        PickerItem(id: '122', name: '越秀区'),
        PickerItem(id: '123', name: '海珠区'),
      ],
      '13': [
        PickerItem(id: '131', name: '香洲区'),
        PickerItem(id: '132', name: '斗门区'),
      ],
      '21': [
        PickerItem(id: '211', name: '玄武区'),
        PickerItem(id: '212', name: '秦淮区'),
      ],
      '22': [
        PickerItem(id: '221', name: '姑苏区'),
        PickerItem(id: '222', name: '虎丘区'),
      ],
      '23': [
        PickerItem(id: '231', name: '梁溪区'),
        PickerItem(id: '232', name: '锡山区'),
      ],
      '31': [
        PickerItem(id: '311', name: '西湖区'),
        PickerItem(id: '312', name: '上城区'),
      ],
      '32': [
        PickerItem(id: '321', name: '海曙区'),
        PickerItem(id: '322', name: '江北区'),
      ],
      '33': [
        PickerItem(id: '331', name: '鹿城区'),
        PickerItem(id: '332', name: '瓯海区'),
      ],
    };

    setState(() {
      districts = districtMap[cityId] ?? [];
      districtsLoading = false;

      if (districts.isNotEmpty && selectedDistrict == null) {
        selectedDistrict = districts[0];
      }
    });
  }

  void _showPicker() async {
    // 弹窗打开时才开始加载数据
    await _loadProvinces();

    // 如果还在加载中，显示加载提示或返回
    if (provincesLoading) {
      // 可选：显示一个加载提示
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('数据加载中，请稍后...')));
      return;
    }

    // 确保有省份数据
    if (provinces.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('暂无地址数据')));
      return;
    }

    // 确保 selectedProvince 不为 null
    if (selectedProvince == null) {
      selectedProvince = provinces[0];
    }

    // 确保 selectedCity 不为 null
    if (selectedCity == null && cities.isNotEmpty) {
      selectedCity = cities[0];
    }

    // 确保 selectedDistrict 不为 null
    if (selectedDistrict == null && districts.isNotEmpty) {
      selectedDistrict = districts[0];
    }

    // 获取当前选中的索引，并确保索引有效
    int provinceIndex = provinces.indexOf(selectedProvince!);
    provinceIndex = provinceIndex >= 0 ? provinceIndex : 0;

    int cityIndex = selectedCity != null ? cities.indexOf(selectedCity!) : 0;
    cityIndex = cityIndex >= 0 && cities.isNotEmpty ? cityIndex : 0;

    int districtIndex = selectedDistrict != null
        ? districts.indexOf(selectedDistrict!)
        : 0;
    districtIndex = districtIndex >= 0 && districts.isNotEmpty
        ? districtIndex
        : 0;

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            // 弹窗内的选中索引
            int localProvinceIndex = provinceIndex;
            int localCityIndex = cityIndex;
            int localDistrictIndex = districtIndex;

            return Container(
              height: 300,
              color: AppColor.surface,
              child: Column(
                children: [
                  // 工具栏
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          '取消',
                          style: TextStyle(color: AppColor.textSecondary),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          print(
                            '选中: ${selectedProvince?.name}, ${selectedCity?.name}, ${selectedDistrict?.name}',
                          );
                          Navigator.pop(context);
                        },
                        child: Text(
                          '确定',
                          style: TextStyle(
                            color: AppColor.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 三级滚轮
                  Expanded(
                    child: Row(
                      children: [
                        // 省份列
                        Expanded(
                          child: provincesLoading
                              ? Center(child: CircularProgressIndicator())
                              : CupertinoPicker(
                                  itemExtent: 40,
                                  scrollController: FixedExtentScrollController(
                                    initialItem: localProvinceIndex,
                                  ),
                                  onSelectedItemChanged: (index) {
                                    localProvinceIndex = index;
                                    selectedProvince = provinces[index];
                                    setModalState(() {});
                                    _loadCities(selectedProvince!.id).then((_) {
                                      setModalState(() {});
                                    });
                                  },
                                  children: provinces
                                      .map(
                                        (item) => Center(
                                          child: Text(
                                            item.name,
                                            style: TextStyle(
                                              color: AppColor.textPrimary,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                        // 城市列
                        Expanded(
                          child: citiesLoading
                              ? Center(child: CircularProgressIndicator())
                              : cities.isEmpty
                              ? Center(
                                  child: Text(
                                    '暂无数据',
                                    style: TextStyle(
                                      color: AppColor.textSecondary,
                                    ),
                                  ),
                                )
                              : CupertinoPicker(
                                  itemExtent: 40,
                                  scrollController: FixedExtentScrollController(
                                    initialItem: localCityIndex,
                                  ),
                                  onSelectedItemChanged: (index) {
                                    localCityIndex = index;
                                    if (index < cities.length) {
                                      selectedCity = cities[index];
                                      setModalState(() {});
                                      _loadDistricts(selectedCity!.id).then((
                                        _,
                                      ) {
                                        setModalState(() {});
                                      });
                                    }
                                  },
                                  children: cities
                                      .map(
                                        (item) => Center(
                                          child: Text(
                                            item.name,
                                            style: TextStyle(
                                              color: AppColor.textPrimary,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                        // 区县列
                        Expanded(
                          child: districtsLoading
                              ? Center(child: CircularProgressIndicator())
                              : districts.isEmpty
                              ? Center(
                                  child: Text(
                                    '暂无数据',
                                    style: TextStyle(
                                      color: AppColor.textSecondary,
                                    ),
                                  ),
                                )
                              : CupertinoPicker(
                                  itemExtent: 40,
                                  scrollController: FixedExtentScrollController(
                                    initialItem: localDistrictIndex,
                                  ),
                                  onSelectedItemChanged: (index) {
                                    localDistrictIndex = index;
                                    if (index < districts.length) {
                                      selectedDistrict = districts[index];
                                      setModalState(() {});
                                    }
                                  },
                                  children: districts
                                      .map(
                                        (item) => Center(
                                          child: Text(
                                            item.name,
                                            style: TextStyle(
                                              color: AppColor.textPrimary,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        foregroundColor: AppColor.textPrimary,
        title: Text('异步三级联动'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(onPressed: _showPicker, child: Text('选择地址')),
            SizedBox(height: 20),
            Text(
              '已选: ${selectedProvince?.name ?? ''} ${selectedCity?.name ?? ''} ${selectedDistrict?.name ?? ''}',
            ),
          ],
        ),
      ),
    );
  }
}

class PickerItem {
  final String id;
  final String name;
  PickerItem({required this.id, required this.name});
}
