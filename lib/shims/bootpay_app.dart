import 'dart:io';
import 'package:bootpay/bootpay.dart';
import 'package:bootpay_bio/constants/bio_constants.dart';
import 'package:bootpay_bio/models/bio_payload.dart';
import 'package:bootpay_bio/bio_container.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../bootpay_bio_api.dart';
import '../config/bio_config.dart';
import '../controller/bio_debounce_close_controller.dart';
import '../models/bio_theme_data.dart';

class BootpayPlatform extends BootpayBioApi {
  bool isShowModal = false;
  int _modalSession = 0;
  BioContainer? bioContainer;
  final BioDebounceCloseController closeController = Get.put(BioDebounceCloseController());
  // final BioController c = Get.put(BioController());

  @override
  void requestPaymentBio(
      {Key? key,
      BuildContext? context,
      BioPayload? payload,
      BioThemeData? themeData,
      bool? showCloseButton,
      Widget? closeButton,
      Widget? bioCardMoreIcon,
      BootpayDefaultCallback? onCancel,
      BootpayDefaultCallback? onError,
      BootpayCloseCallback? onClose,
      // BootpayCloseCallback? onCloseHardware,
      BootpayDefaultCallback? onIssued,
      BootpayConfirmCallback? onConfirm,
      BootpayAsyncConfirmCallback? onConfirmAsync,
      BootpayDefaultCallback? onDone}) {

    if (context == null) return;

    // c.isPasswordMode = false;

    showModalBioContainer(
        key: key,
        payload: payload,
        themeData: themeData,
        showCloseButton: showCloseButton,
        closeButton: closeButton,
        bioCardMoreIcon: bioCardMoreIcon,
        onCancel: onCancel,
        onError: onError,
        onClose: onClose,
        onIssued: onIssued,
        onConfirm: onConfirm,
        onConfirmAsync: onConfirmAsync,
        onDone: onDone,
        context: context,
        easyType: BioConstants.EASY_TYPE_BIO
    );
  }

  void showModalBioContainer({

        Key? key,
        BioPayload? payload,
        BioThemeData? themeData,
        bool? showCloseButton,
        Widget? closeButton,
        Widget? bioCardMoreIcon,
        BootpayDefaultCallback? onCancel,
        BootpayDefaultCallback? onError,
        BootpayCloseCallback? onClose,
        // BootpayCloseCallback? onCloseHardware,
        BootpayDefaultCallback? onIssued,
        BootpayConfirmCallback? onConfirm,
        BootpayAsyncConfirmCallback? onConfirmAsync,
        BootpayDefaultCallback? onDone,
        BuildContext? context,
        int? easyType,
        bool? isEditMode,

      }) {

    if(context == null) return;
    
    // 이전 모달이 완전히 닫히지 않았을 경우를 대비해 강제로 리셋
    if(isShowModal == true) {
      BootpayPrint("Previous modal still showing, forcing reset");
      isShowModal = false;
      closeController.isBootpayShow = false;
    }

    // 한 번 띄운 결제창의 onClose 는 한 번만 알린다
    final int session = ++_modalSession;
    bool isCloseNotified = false;
    void closeOnce() {
      if(isCloseNotified) return;
      isCloseNotified = true;
      if (onClose != null) onClose();
    }

    bioContainer = BioContainer(
      key: key,
      payload: payload,
      themeData: themeData,
      showCloseButton: showCloseButton,
      closeButton: closeButton,
      bioCardMoreIcon: bioCardMoreIcon,
      onCancel: onCancel,
      onError: onError,
      onClose: closeOnce,
      // onCloseHardware: onCloseHardware,
      onIssued: onIssued,
      onConfirm: onConfirm,
      onConfirmAsync: onConfirmAsync,
      onDone: onDone,
      easyType: easyType,
      isEditMode: isEditMode,
    );

    isShowModal = true;
    closeController.isBootpayShow = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return bioContainer!;
      },
    ).whenComplete(() {
      BootpayPrint("Modal bottom sheet completed, resetting flags");
      // 닫히는 사이 새 결제창이 떴으면 그 창의 상태를 건드리지 않는다
      if(session != _modalSession) return;
      isShowModal = false;

      if(closeController.isBootpayShow) { //즉시 실행
        BootpayPrint("bootpayClose call 즉시실행");
        closeController.isBootpayShow = false;
        closeOnce();
      }

      // closeController.isBootpayShow = false;
      
      // if (onClose != null) onClose();

      // print('Hey there, I\'m calling after hide bottomSheet');
    });
  }

  @override
  void requestPaymentPassword(
      {Key? key,
      BuildContext? context,
      BioPayload? payload,
      BioThemeData? themeData,
      bool? showCloseButton,
      Widget? closeButton,
      Widget? bioCardMoreIcon,
      BootpayDefaultCallback? onCancel,
      BootpayDefaultCallback? onError,
      BootpayCloseCallback? onClose,
      // BootpayCloseCallback? onCloseHardware,
      BootpayDefaultCallback? onIssued,
      BootpayConfirmCallback? onConfirm,
      BootpayAsyncConfirmCallback? onConfirmAsync,
      BootpayDefaultCallback? onDone}) {
    // TODO: implement requestPaymentPassword

    if (context == null) return;

    showModalBioContainer(
        key: key,
        payload: payload,
        themeData: themeData,
        showCloseButton: showCloseButton,
        closeButton: closeButton,
        bioCardMoreIcon: bioCardMoreIcon,
        onCancel: onCancel,
        onError: onError,
        onClose: onClose,
        onIssued: onIssued,
        onConfirm: onConfirm,
        onConfirmAsync: onConfirmAsync,
        onDone: onDone,
        context: context,
        easyType: BioConstants.EASY_TYPE_PASSWORD
    );
  }
  @override
  void requestPaymentPasswordNoBilling(
      {Key? key,
        BuildContext? context,
        BioPayload? payload,
        BioThemeData? themeData,
        bool? showCloseButton,
        Widget? closeButton,
        Widget? bioCardMoreIcon,
        BootpayDefaultCallback? onCancel,
        BootpayDefaultCallback? onError,
        BootpayCloseCallback? onClose,
        // BootpayCloseCallback? onCloseHardware,
        BootpayDefaultCallback? onIssued,
        BootpayConfirmCallback? onConfirm,
        BootpayAsyncConfirmCallback? onConfirmAsync,
        BootpayDefaultCallback? onDone}) {
    // TODO: implement requestPaymentPassword

    if (context == null) return;

    showModalBioContainer(
        key: key,
        payload: payload,
        themeData: themeData,
        showCloseButton: showCloseButton,
        closeButton: closeButton,
        bioCardMoreIcon: bioCardMoreIcon,
        onCancel: onCancel,
        onError: onError,
        onClose: onClose,
        onIssued: onIssued,
        onConfirm: onConfirm,
        onConfirmAsync: onConfirmAsync,
        onDone: onDone,
        context: context,
        easyType: BioConstants.EASY_TYPE_PASSWORD_NO_BILL
    );
  }


  @override
  void requestEditPayment({
    Key? key,
    BuildContext? context,
    String? userToken,
    BioThemeData? themeData,
    BootpayDefaultCallback? onCancel,
    BootpayDefaultCallback? onError,
    BootpayCloseCallback? onClose,
    BootpayDefaultCallback? onDone}) {

    BioPayload payload = BioPayload();
    payload.userToken = userToken;

    showModalBioContainer(
        key: key,
        payload: payload,
        context: context,
        themeData: themeData,
        onCancel: onCancel,
        onError: onError,
        onClose: onClose,
        onDone: onDone,
        isEditMode: true,
    );
  }

  @override
  String applicationId(String webApplicationId, String androidApplicationId,
      String iosApplicationId) {
    if (Platform.isIOS)
      return iosApplicationId;
    else
      return androidApplicationId;
  }

  @override
  void removePaymentWindow(BuildContext context) {
    dismiss(context);
  }

  @override
  void dismiss(BuildContext context) {
    BootpayPrint("bootpayClose call dismiss: ${isShowModal} ");
    if(isShowModal == true) {
      Navigator.of(context).pop();
      isShowModal = false; //webview에서 실행되는 쓰레드의 경우 중단되는 버그가 있어서 수행 후 상태변경
      closeController.isBootpayShow = false; // closeController도 함께 리셋
    }
  }

  @override
  void transactionConfirm() {
    // if(webView != null) webView!.transactionConfirm(data);
    bioContainer?.transactionConfirm();
    // passwordContainer?.transactionConfirm();
  }
}
