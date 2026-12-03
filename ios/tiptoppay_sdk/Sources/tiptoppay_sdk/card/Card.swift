//
//  Card.swift
//  TipTopPay
//
//  Created by TipTopPay on 08.09.2020.
//  Copyright © 2020 TipTopPay. All rights reserved.
//

import Foundation
import UIKit

public enum CardType: String {
    case unknown = "Unknown"
    case visa = "Visa"
    case masterCard = "MasterCard"
    case maestro = "Maestro"
    case mir = "MIR"
    case jcb = "JCB"
    case americanExpress = "AmericanExpress"
    case troy = "Troy"
    
    public func toString() -> String {
        return self.rawValue
    }

}

public struct Card {
    private static let publicKeyVersion = "04"
    private static let publicKey = "-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEArBZ1NNjvszen6BNWsgyD\nUJvDUZDtvR4jKNQtEwW1iW7hqJr0TdD8hgTxw3DfH+Hi/7ZjSNdH5EfChvgVW9wt\nTxrvUXCOyJndReq7qNMo94lHpoSIVW82dp4rcDB4kU+q+ekh5rj9Oj6EReCTuXr3\nfoLLBVpH0/z1vtgcCfQzsLlGkSTwgLqASTUsuzfI8viVUbxE1a+600hN0uBh/CYK\noMnCp/EhxV8g7eUmNsWjZyiUrV8AA/5DgZUCB+jqGQT/Dhc8e21tAkQ3qan/jQ5i\n/QYocA/4jW3WQAldMLj0PA36kINEbuDKq8qRh25v+k4qyjb7Xp4W2DywmNtG3Q20\nMQIDAQAB\n-----END PUBLIC KEY-----"

    
    public static func isCardNumberValid(_ cardNumber: String?) -> Bool {
        guard let cardNumber = cardNumber else {
            return false
        }
        
        let number = cardNumber.onlyNumbers()
        guard number.count >= 13 && number.count <= 19 else {
            return false
        }
        
        var checkSum = 0
        
        for element in stride(from: number.count - 1, through: 0, by: -2) {
            checkSum += Int(String(number[number.index(number.startIndex, offsetBy: element)])) ?? 0
        }
        
        for i in stride(from: number.count - 2, through: 0, by: -2) {
            let n = (Int(String(number[number.index(number.startIndex, offsetBy: i)])) ?? 0) * 2
            checkSum += n > 9 ? n - 9 : n
        }
        
        return checkSum % 10 == 0
    }

    public static func isExpDateValid(_ expDate: String?) -> Bool {
        guard let expDate = expDate else {
            return false
        }
        guard expDate.count == 5 else {
            return false
        }
        
        guard let month = Int(expDate.prefix(2)) else {
            return false
        }
        
        return month > 0 && month <= 12

    }
    
    public static func isCvvValid(_ cardNumber: String?, _ cvv: String?) -> Bool {
        guard let cvv = cvv else {
            return false
        }
        
        if (cvv.count == 3) || cvv.count == 4 {
            return true
        }
        
        guard let cardNumber = cardNumber else {
            return false
        }

        if (isUzcardCard(cardNumber: cardNumber) || isHumoCard(cardNumber: cardNumber) ) {
            return true
        }
        
        return false
    }
    
    public static func isUzcardCard(cardNumber: String?) -> Bool {
        //Uzcard 8600
        return cardNumber?.prefix(4) == "8600"
    }

    public static func isHumoCard(cardNumber: String?) -> Bool {
        //Humo 9860
        return cardNumber?.prefix(4) == "9860"
    }
    
    public static func cardType(from cardNumber: String) -> CardType {
        let cleanCardNumber = self.cleanCreditCardNo(cardNumber)
        
        guard cleanCardNumber.count > 0 else {
            return .unknown
        }
        
        let first = String(cleanCardNumber.first!)
        
        guard first != "4" else {
            return .visa
        }
        
        guard first != "6" else {
            return .maestro
        }
        
        guard cleanCardNumber.count >= 2 else {
            return .unknown
        }
        
        let indexTwo = cleanCardNumber.index(cleanCardNumber.startIndex, offsetBy: 2)
        let firstTwo = String(cleanCardNumber[..<indexTwo])
        let firstTwoNum = Int(firstTwo) ?? 0
        
        if firstTwoNum == 35 {
            return .jcb
        } else if firstTwoNum == 34 || firstTwoNum == 37 {
            return .americanExpress
        } else if firstTwoNum == 50 || (firstTwoNum >= 56 && firstTwoNum <= 69) {
            return .maestro
        } else if (firstTwoNum >= 51 && firstTwoNum <= 55) {
            return .masterCard
        }
        
        guard cleanCardNumber.count >= 4 else {
            return .unknown
        }
        
        let indexFour = cleanCardNumber.index(cleanCardNumber.startIndex, offsetBy: 4)
        let firstFour = String(cleanCardNumber[..<indexFour])
        let firstFourNum = Int(firstFour) ?? 0
        
        if firstFourNum >= 2200 && firstFourNum <= 2204 {
            return .mir
        }
        
        if firstFourNum >= 2221 && firstFourNum <= 2720 {
            return .masterCard
        }
        
        guard cleanCardNumber.count >= 6 else {
            return .unknown
        }
        
        let indexSix = cleanCardNumber.index(cleanCardNumber.startIndex, offsetBy: 6)
        let firstSix = String(cleanCardNumber[..<indexSix])
        let firstSixNum = Int(firstSix) ?? 0

        if firstSixNum >= 979200 && firstSixNum <= 979289 {
            return .troy
        }
        
        return .unknown
    }
    
    /// Метод создания криптограммы с внешним ключом
    public static func createHexPacketFromData(cardNumber: String, expDate: String, cvv: String, merchantPublicID: String, publicKey: String, keyVersion: Int) -> String? {
        guard self.isCardNumberValid(cardNumber) else {
            return nil
        }
        guard self.isExpDateValid(expDate) else {
            return nil
        }
        
        let cardDateComponents = expDate.components(separatedBy: "/")
        let year = cardDateComponents[1]
        let month = cardDateComponents[0]
        let cardDateString = year + month
        
        let cleanCardNumber = self.cleanCreditCardNo(cardNumber)
        let decryptedCryptogram = String.init(format: "%@@%@@%@@%@", cleanCardNumber, cardDateString, cvv, merchantPublicID)
        
       guard let cryptogramData = try? RSAUtils.encryptWithRSAPublicKey(str: decryptedCryptogram, pubkeyBase64: publicKey) else {
            return nil
        }
        
        let cryptogramString = RSAUtils.base64Encode(cryptogramData)
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
        
        let first = String(cleanCardNumber.prefix(6))
        let last = String(cleanCardNumber.suffix(4))
        
        let convertKeyVersion = String(keyVersion)
        
        let cardInfo = CardInfo(FirstSixDigits: first, LastFourDigits: last, ExpDateMonth: month, ExpDateYear: year)
        let object = CryptogramType(CardInfo: cardInfo, version: convertKeyVersion, value: cryptogramString)
        guard let encode = try? JSONEncoder().encode(object) else { return nil }
        let encodeBase64 = RSAUtils.base64Encode(encode)
        
        return encodeBase64
    }
    
    /// depricated
    public static func makeCardCryptogramPacket(cardNumber: String, expDate: String, cvv: String, merchantPublicID: String) -> String? {
        guard self.isCardNumberValid(cardNumber) else {
            return nil
        }
        guard self.isExpDateValid(expDate) else {
            return nil
        }
        
        let cardDateComponents = expDate.components(separatedBy: "/")
        let cardDateString = "\(cardDateComponents[1])\(cardDateComponents[0])"
        
        let cleanCardNumber = self.cleanCreditCardNo(cardNumber)
        let decryptedCryptogram = String.init(format: "%@@%@@%@@%@", cleanCardNumber, cardDateString, cvv, merchantPublicID)
        
        guard let cryptogramData = try? RSAUtils.encryptWithRSAPublicKey(str: decryptedCryptogram, pubkeyBase64: publicKey) else {
            return nil
        }
        let cryptogramString = RSAUtils.base64Encode(cryptogramData)
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
        
        var packetString = "01"
        let startIndex = cleanCardNumber.index(cleanCardNumber.startIndex, offsetBy: 6)
        let endIndex = cleanCardNumber.index(cleanCardNumber.endIndex, offsetBy: -4)
        packetString.append(String(cleanCardNumber[cleanCardNumber.startIndex..<startIndex]))
        packetString.append(String(cleanCardNumber[endIndex..<cleanCardNumber.endIndex]))
        packetString.append(cardDateString)
        packetString.append(self.publicKeyVersion)
        packetString.append(cryptogramString)
        
        return packetString
    }
    
    public static func makeCardCryptogramPacketForCvv(cvv: String) -> String? {
        guard let cryptogramData = try? RSAUtils.encryptWithRSAPublicKey(str: cvv, pubkeyBase64: publicKey) else {
            return nil
        }
        let cryptogramString = RSAUtils.base64Encode(cryptogramData)
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
        
        var packetString = "03"
        packetString.append(self.publicKeyVersion)
        packetString.append(cryptogramString)
        
        return packetString
    }
    
    public static func cleanCreditCardNo(_ creditCardNo: String) -> String {
        return creditCardNo.components(separatedBy: CharacterSet.decimalDigits.inverted).joined(separator: "")
    }
}

