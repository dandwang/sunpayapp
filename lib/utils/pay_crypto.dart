import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:ecdsa/ecdsa.dart';
import 'package:encrypt/encrypt.dart';
import 'package:elliptic/ecdh.dart';
import 'package:elliptic/elliptic.dart';

import '../i18n/strings.g.dart';

class KeyPair {
  KeyPair({ required this.privateKey });

  /// appending keypair
  final _pubPending = '3059301306072a8648ce3d020106082a8648ce3d030107034200';
  // final _priPending = '3041020100301306072a8648ce3d020106082a8648ce3d030107042730250201010420';

  /// 私钥
  final PrivateKey privateKey;
  String get privateKeyText => privateKey.toHex();
  String get safePrivateKeyText => _aesEncrypt(privateKeyText);

  /// 公钥
  PublicKey get publicKey => privateKey.publicKey;
  String get publicKeyText => base64Encode(_hexToBytes('$_pubPending${publicKey.toHex()}'));
  String get safePublicKeyText => _aesEncrypt(publicKeyText);

  /// 共享密钥
  late String _shared;

  /// AES加密
  String _aesEncrypt(String msg) {
    final sha1_2 = _sha1prng(_shared);
    final key = Uint8List.fromList(_hexToBytes(sha1_2));
    final ase = AES(Key(key), mode: AESMode.ecb);
    return ase.encrypt(utf8.encode(msg)).base64;
  }

  /// sha1 twice
  String _sha1prng(String kv) {
    final result = _hexToBytes(kv);
    final hash = sha1.convert(result);
    return sha1.convert(hash.bytes).toString().substring(0, 32);
  }
}

class PayCrypto {
  PayCrypto() {
    _ec = getP256();
    _keyPair1 = KeyPair(privateKey: _ec.generatePrivateKey());
  }

  /// ecc instance
  late EllipticCurve _ec;

  /// keypair 用于交换公钥
  late KeyPair _keyPair1;

  /// final keypair 用于真正的签名
  KeyPair? _keyPair2;

  /// 获取公钥
  String get publicKeyText => _keyPair2?.publicKeyText ?? _keyPair1.publicKeyText;
  String get safePublicKeyText => _keyPair2?.safePublicKeyText ?? _keyPair1.safePublicKeyText;

  /// 重新生成曲线和密钥对
  void reset() {
    _ec = getP256();
    _keyPair1 = KeyPair(privateKey: _ec.generatePrivateKey());
    _keyPair2 = null;
  }

  /// Verify
  bool guard(String msg, String str) {
    final hash = sha1.convert(utf8.encode(msg)).toString();
    final signer = signature(_keyPair2!.privateKey, _hexToBytes(hash));
    return verify(_keyPair2!.publicKey, _hexToBytes(hash), signer);
  }
  
  /// Sign message
  String sign(String msg) {
    if (msg.isEmpty) {
      throw Exception(t.error.common.dataCanNotBeEmpty);
    }
    final hash = sha1.convert(utf8.encode(msg));
    final signer = signature(_keyPair2!.privateKey, hash.bytes);
    return base64Encode(signer.toDER());
  }

  /// 使用该函数创建贡献密钥
  void _createShare(Curve curve, String remoteKey) {
    final hex = _base64ToHex(remoteKey);
    final publicKey = _ec.hexToPublicKey(hex.substring(hex.length - 130));
    _keyPair2!._shared = computeSecretHex(_keyPair1.privateKey, publicKey);
  }

  /// 加密公钥
  void encrypt(String remotePublicKey) {
    _keyPair2 = KeyPair(privateKey: _ec.generatePrivateKey());
    _createShare(_ec, remotePublicKey);
  }
}

/// base64 to hex
String _base64ToHex(String str) {
  final bytes = base64Decode(str);
  return _bytesToHex(bytes);
}

/// Bytes to hex
String _bytesToHex(List<int> bytes) {
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// Convert hex to bytes
List<int> _hexToBytes(String hex) {
  var result = <int>[];
  for (var i = 0; i < hex.length; i += 2) {
    result.add(int.parse(hex.substring(i, i + 2), radix: 16));
  }
  return result;
}