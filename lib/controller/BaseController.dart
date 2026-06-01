import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/Refresher.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/auth/auth_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BaseController extends GetxController with NetworkCallback implements IRefresher {
  Refresher? refresher;
  int page = 1;
  Function()? load;
  var totalSize = 0.obs;

  BaseController({this.load}) {
    refresher = Refresher(this);
  }

  void sendReq( NetworkParams api, model, { Map<String, dynamic>? data, Map<String, dynamic>? queryParameters, NetworkCallback? callback }) {
    return sendRequest(
      model,
      path: api.path,
      method: api.method,
      isForm: api.isForm,
      data: data,
      queryParameters: queryParameters,
      callback: callback,
    );
  }

  void sendRequest(
    model, {
    path,
    data,
    method,
    queryParameters,
    isForm = false,
    doNotShowProgressBar = false,
    NetworkCallback? callback,
  }) {
    data ??= {};
    // this.doNotShowProgressBar = doNotShowProgressBar;
    onReqStart();
    Future<Map<String, dynamic>?> future = NetworkManager().sendRequest(
      path: path,
      data: data,
      method: method,
      callback: this,
      isForm: isForm,
      queryParameters: queryParameters,
    );
    future.then((value) => {
            if (value == null) {
              onReqError(-1, "network error")
            } else if (value['code'] == 401) {
              // onReqError(401, "login expired"),
              Get.offAll(AuthPage()),
            }
            else if (value['code'] == 200) {
              if (model is BaseConvert) {
                model = model.parseFromMap(value),
                print('解析成功 ${model.toString()}'),
                if (callback != null) {
                  callback.onReqSuccess(model, value['code'], value['message'], value['path']),
                } else {
                  onReqSuccess(model, value['code'], value['message'], value['path'], ),
                }
              } else {
                  {print("not ok"), onReqError(value['code'], '')},
              }
            } else {
                print("${value['code']}, ${value['message']}"),
                onReqError(value['code'], value['message']),
            },
            onReqFinish(),
          },
        )
        .catchError((e) {
          print('数据错误 ${e}');
          onReqError(-1, 'data error');
          onReqFinish();
        });
  }

  @override
  void onReqError(int code, String message) {
    print("onReqError: $code, $message");
    refresher?.notifyRequestFailed();
  }

  @override
  void onReqFinish() {
    refresher?.finish();
  }

  @override
  void onReqStart() {
    // TODO: implement onReqStart
  }

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    print("onReqSuccess");
  }

  Widget? buildEmptyPage() {
    Widget? emptyView = buildEmptyView();
    Widget? initView = buildInitView();
    if (refresher != null) {
      if (refresher!.data == null) {
        return initView == null ? H(10) : initView;
      } else if (refresher!.data?.length == 0) {
        return emptyView == null
            ? Center(child: VImage('placeholder_no_data'))
            : emptyView;
      } else {
        return null;
      }
    }
    return Center(child: VImage('placeholder_no_data'));
  }

  Widget? buildEmptyView() {}
  Widget? buildInitView() {}
  
  @override
  void finishLoadMoreWithNoMoreData() {
    refresher?.finish();
  }
  
  @override
  void onLoadMore() {
    refresher?.mode = Mode.loadMore;
    page++;
    load?.call();
  }
  
  @override
  void onRefresh() {
    refresher?.mode = Mode.refresh;
    page = 1;
    load?.call();
  }
}
