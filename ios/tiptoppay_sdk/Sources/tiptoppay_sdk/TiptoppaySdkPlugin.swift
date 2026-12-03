import Flutter
import UIKit
import WebKit
import PassKit

import Foundation

public class TiptoppaySdkPlugin: NSObject, FlutterPlugin {

    var threeDsProcessor: ThreeDsProcessor?
    var delegate: MyAppThreeDsDelegate?

    var lastPaymentResult: FlutterResult?
    let paymentNetworks = [PKPaymentNetwork.visa, PKPaymentNetwork.masterCard]

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "tiptoppay_sdk", binaryMessenger: registrar.messenger())
    let instance = TiptoppaySdkPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  /// Resolves the controller to present from at call time, so the plugin works both with the
  /// UIScene lifecycle (no windows exist at didFinishLaunching) and the legacy app lifecycle.
  private func presentingViewController() -> UIViewController? {
      let windows = UIApplication.shared.connectedScenes
          .compactMap { $0 as? UIWindowScene }
          .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
          .flatMap { $0.windows }
      let window = windows.first(where: { $0.isKeyWindow }) ?? windows.first
      var controller = window?.rootViewController
      while let presented = controller?.presentedViewController {
          controller = presented
      }
      return controller
  }

  private func noViewControllerError() -> FlutterError {
      return FlutterError(code: "NO_VIEW_CONTROLLER", message: "Unable to find a view controller to present from", details: nil)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
          switch  call.method {
          case "isValidNumber":
              let valid = isValidNumber(call)
              result(valid)
          case "isValidExpiryDate":
              let valid = isValidExpiryDate(call)
              result(valid)
          case "cardCryptogram":
              let argument = cardCryptogram(call)
              result(argument)
          case "createHexPacketFromData":
              let argument = createHexPacketFromData(call)
              result(argument)
          case "show3ds":
              show3ds(call, result: result)
          case "isApplePayAvailable":
              checkIsApplePayAvailable(call, result: result)
          case "requestApplePayPayment":
              requestApplePayPayment(call, result: result)
          default:
              result(FlutterMethodNotImplemented)
          }
      }

      private func isValidNumber(_ call: FlutterMethodCall) -> Bool {
          let params = call.arguments as! [String: Any]
          let cardNumber = params["cardNumber"] as? String
          return Card.isCardNumberValid(cardNumber)
      }

      private func isValidExpiryDate(_ call: FlutterMethodCall) -> Bool {
          let params = call.arguments as! [String: Any]
          let expiryDate = params["expiryDate"] as? String
          return Card.isExpDateValid(expiryDate)
      }

      private func createHexPacketFromData(_ call: FlutterMethodCall) -> [String: Any?] {
          let params = call.arguments as! [String: Any]
          let cardNumber = params["cardNumber"] as! String
          let cardDate = params["cardDate"] as! String
          let cardCVC = params["cardCVC"] as! String
          let publicId = params["publicId"] as! String
          let publicKey = params["publicKey"] as! String
          let keyVersion = params["keyVersion"] as! Int
                    
          let cardCryptogram = Card.createHexPacketFromData(cardNumber: cardNumber, expDate: cardDate, cvv: cardCVC, merchantPublicID: publicId, publicKey: publicKey, keyVersion: keyVersion)

          let arguments: [String: Any?] = [
              "cryptogram": cardCryptogram,
              "error": nil,
          ]
          return arguments
      }

      private func cardCryptogram(_ call: FlutterMethodCall) -> [String: Any?] {
                let params = call.arguments as! [String: Any]
                let cardNumber = params["cardNumber"] as! String
                let cardDate = params["cardDate"] as! String
                let cardCVC = params["cardCVC"] as! String
                let publicId = params["publicId"] as! String

          let cardCryptogram = Card.makeCardCryptogramPacket(cardNumber: cardNumber, expDate: cardDate, cvv: cardCVC, merchantPublicID: publicId)

                let arguments: [String: Any?] = [
                    "cryptogram": cardCryptogram,
                    "error": nil,
                ]
                return arguments
            }

      private func show3ds(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
          
           let params = call.arguments as! [String: Any]
           let acsUrl = params["acsUrl"] as! String
           let transactionId = params["transactionId"] as! String
           let paReq = params["paReq"] as! String

           let threeDsData = ThreeDsData.init(transactionId: transactionId, paReq: paReq, acsUrl: acsUrl)
          
           delegate = MyAppThreeDsDelegate()

           delegate?.closureAuthCompleted = { md, paRes in
               result(["md": md, "paRes": paRes])
               self.delegate = nil
               self.threeDsProcessor = nil
           }

           delegate?.closureAuthFailed = { html in
               result(FlutterError(code: "AuthorizationFailed", message: "authorizationFailed", details: nil))
               self.delegate = nil
               self.threeDsProcessor = nil
           }
          
          guard let viewController = presentingViewController() else {
              delegate = nil
              result(noViewControllerError())
              return
          }

          threeDsProcessor = ThreeDsProcessor.init()

          threeDsProcessor?.make3DSPayment(with: viewController, data: threeDsData, delegate: delegate!)
      }

      private func checkIsApplePayAvailable(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
          let isAvailable = PKPaymentAuthorizationViewController.canMakePayments(usingNetworks: paymentNetworks)
          result(isAvailable)
      }

      private func requestApplePayPayment(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
          let params = call.arguments as! [String: Any]
          let merchantId = params["merchantId"] as! String
          let currencyCode = params["currencyCode"] as! String
          let countryCode = params["countryCode"] as! String
          let products = params["products"] as! Array<[String: String]>

          // Получение информации о товарах выбранных пользователем
          var paymentItems: [PKPaymentSummaryItem] = []
          for product in products {
              let productName = product["name"]!
              let productPrice = product["price"]!
              let amountValue = Double(productPrice)
              let amount = NSDecimalNumber(value: amountValue!)
              let paymentItem = PKPaymentSummaryItem.init(label: productName, amount: amount)
              paymentItems.append(paymentItem)
          }

          // Формируем запрос для Apple Pay
          let request = PKPaymentRequest()
          request.merchantIdentifier = merchantId
          request.supportedNetworks = paymentNetworks
          request.merchantCapabilities = PKMerchantCapability.capability3DS // Возможно использование 3DS
          request.countryCode = countryCode
          request.currencyCode = currencyCode
          request.paymentSummaryItems = paymentItems

          guard let viewController = presentingViewController() else {
              result(noViewControllerError())
              return
          }
          guard let applePayController = PKPaymentAuthorizationViewController(paymentRequest: request) else {
              result(FlutterError(code: "APPLE_PAY_UNAVAILABLE", message: "Unable to create Apple Pay payment request", details: nil))
              return
          }

          lastPaymentResult = result
          applePayController.delegate = self
          viewController.present(applePayController, animated: true, completion: nil)
      }
  }

  extension TiptoppaySdkPlugin: PKPaymentAuthorizationViewControllerDelegate {
      public func paymentAuthorizationViewController(_ controller: PKPaymentAuthorizationViewController, didAuthorizePayment payment: PKPayment, completion: @escaping ((PKPaymentAuthorizationStatus) -> Void)) {
          completion(PKPaymentAuthorizationStatus.success)

          // Конвертируем объект PKPayment в строку криптограммы
          // A FlutterResult must be called exactly once, so it is cleared after use.
          guard let cryptogram = payment.convertToString() else {
              lastPaymentResult?(FlutterError(code: "PK_PAYMENT_CONVERT_ERROR", message: "Can't convert pk payment", details: nil))
              lastPaymentResult = nil
              return
          }

          lastPaymentResult?(cryptogram)
          lastPaymentResult = nil
      }

      public func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
          controller.dismiss(animated: true, completion: nil)
          // Reached without an authorized payment only when the user closed the sheet.
          lastPaymentResult?(FlutterError(code: "CANCELED", message: "Payment canceled", details: nil))
          lastPaymentResult = nil
      }
  }

class MyAppThreeDsDelegate: ThreeDsDelegate {
    
    func onAuthorizationCompleted(with md: String, paRes: String) {
        
        closureAuthCompleted?(md, paRes)
    }
    
    func onAuthorizationFailed(with html: String) {
        closureAuthFailed?(html)
    }
    
    var closureAuthCompleted: ((_ md: String, _ paRes: String) -> Void)?

    var closureAuthFailed: ((_ html: String) -> Void)?
}
