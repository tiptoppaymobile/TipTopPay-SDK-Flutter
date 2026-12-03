package inc.tiptoppay.tiptoppay_sdk

import inc.tiptoppay.tiptoppay_sdk.card.Card
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.mockito.Mockito

/*
 * Unit tests of the Kotlin portion of the plugin.
 *
 * Once you have built the plugin's example app, run them from the `example/android/` directory:
 * `./gradlew :tiptoppay_sdk:testDebugUnitTest`, or directly from Android Studio.
 */
internal class TiptoppaySdkPluginTest {
  @Test
  fun onMethodCall_isValidNumber_returnsLuhnCheckResult() {
    val plugin = TiptoppaySdkPlugin()

    val valid: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
    plugin.onMethodCall(MethodCall("isValidNumber", mapOf("cardNumber" to "4242424242424242")), valid)
    Mockito.verify(valid).success(true)

    val invalid: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
    plugin.onMethodCall(MethodCall("isValidNumber", mapOf("cardNumber" to "4242424242424241")), invalid)
    Mockito.verify(invalid).success(false)
  }

  @Test
  fun onMethodCall_isValidExpiryDate_checksMonth() {
    val plugin = TiptoppaySdkPlugin()

    val valid: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
    plugin.onMethodCall(MethodCall("isValidExpiryDate", mapOf("expiryDate" to "12/30")), valid)
    Mockito.verify(valid).success(true)

    val invalid: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
    plugin.onMethodCall(MethodCall("isValidExpiryDate", mapOf("expiryDate" to "13/30")), invalid)
    Mockito.verify(invalid).success(false)
  }

  @Test
  fun onMethodCall_unknownMethod_isNotImplemented() {
    val plugin = TiptoppaySdkPlugin()
    val result: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)

    plugin.onMethodCall(MethodCall("unknownMethod", null), result)

    Mockito.verify(result).notImplemented()
  }

  @Test
  fun card_isValidNumber_rejectsEmptyAndNull() {
    assertFalse(Card.isValidNumber(null))
    assertFalse(Card.isValidNumber(""))
    assertTrue(Card.isValidNumber("5555555555554444"))
  }
}
