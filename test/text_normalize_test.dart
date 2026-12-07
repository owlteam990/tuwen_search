import 'package:flutter_test/flutter_test.dart';
import 'package:tuwen_search/domain/text_normalize.dart';

void main() {
  test('normalize strips spaces and casefolds', () {
    expect(normalizeText('付款 成功'), '付款成功');
    expect(normalizeText('Paid'), 'paid');
  });

  test('fullwidth ascii maps to halfwidth', () {
    expect(normalizeText('Ｐａｉｄ'), 'paid');
  });

  test('any-keyword match', () {
    final hits = matchKeywords(
      ocrText: '订单 已完成 谢谢',
      keywords: ['发票', '已完成'],
    );
    expect(hits, ['已完成']);
  });

  test('require all keywords', () {
    final miss = matchKeywords(
      ocrText: '订单已完成',
      keywords: ['订单', '发票'],
      requireAll: true,
    );
    expect(miss, isEmpty);

    final hit = matchKeywords(
      ocrText: '订单发票已完成',
      keywords: ['订单', '发票'],
      requireAll: true,
    );
    expect(hit, ['订单', '发票']);
  });

  test('parse keywords by comma and newline', () {
    expect(parseKeywords('付款成功,收据\n发票'), ['付款成功', '收据', '发票']);
  });
}
