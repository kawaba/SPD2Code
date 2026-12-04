#### 例外処理（`〇`）

例外処理は `〇─try:`・`〇─catch:`・`〇─finally:` の枝を同じ縦線の上に並べて書き、それぞれの処理は子ノードに書く。

| SPDの書き方 | 生成するJava |
|---|---|
| `〇─try:`（右が空） | `try { … }` |
| `〇─try: リソース`（言葉で書いても式で書いてもよい） | try-with-resources（パターンB） |
| `〇─catch: 例外型 変数` | `catch (例外型 変数)` |
| `〇─catch: 例外型`（変数を省く） | `catch (例外型 e)`（変数 `e` を補う） |
| `〇─catch:`（右が空） | `catch (Exception e)` |
| `〇─catch: (例外型A, 例外型B) 変数` | `catch (例外型A \| 例外型B 変数)`（マルチキャッチ。変数を省けば `e` を補う） |
| `〇─finally:` | `finally { … }` |

- **変数名はSPDのとおりに使う**（`ex` と書かれていれば `ex`）。
- `〇─catch:` の枝は複数並べてよい。SPDの順に `catch` 句を並べる。
- **全角と半角は区別しない。** `〇─try：`・`〇─catch：（IOException，NumberFormatException）　e` のように、コロン・カッコ・区切りのスペースが全角でも同じに読む。
- **旧記法も使える。** コロンの無い `〇─try` は、右が空の `〇─try:` と同じに読む。
- マルチキャッチに並べた型どうしが親子関係（`IOException` と `FileNotFoundException` など）だと、コンパイルエラーになる。
  **SPDのとおりに生成し**、生成後の報告ブロックの外に、次の1文を書く（`## 0.5` の6）。
  「（メソッド名）の catch の `IOException` と `FileNotFoundException` は親子関係の型なので、マルチキャッチにできません。親の型だけを書くか、catch の枝を分けてください。」

##### パターンA：try / catch / finally

```
├─〇─try:
│  │  └─通常処理
│  〇─catch: NumberFormatException e
│  │     └─例外時の処理
│  〇─finally:
│        └─後始末の処理
```
```java
try {
    通常処理;
} catch (NumberFormatException e) {
    例外時の処理;
} finally {
    後始末の処理;
}
```

`〇─catch:` の右を空にすると `catch (Exception e)`、型を並べるとマルチキャッチになる。
```
├─〇─try:
│  │  └─通常処理
│  〇─catch: (IOException, NumberFormatException) ex
│        └─例外時の処理
```
```java
try {
    通常処理;
} catch (IOException | NumberFormatException ex) {
    例外時の処理;
}
```

##### パターンB：try-with-resources

`〇─try:` の右にリソースが書かれている場合は try-with-resources にする。リソースは式で書いても、言葉で書いてもよい。
```
├─〇─try: var in = Files.newBufferedReader(path) によりファイルを開く
│  │  └─通常処理
│  〇─catch: IOException e
│        └─エラー処理
```
```java
try (var in = Files.newBufferedReader(path)) {
    通常処理;
} catch (IOException e) {
    エラー処理;
}
```

##### パターンC：例外を投げる（`…を投げる`・`…を発生させる`）


`（例外型）を投げる` は `throw new （例外型）(…);` を生成する。動詞は「投げる」「発生させる」のどちらでもよい。
コンストラクタの引数は、同じ行に `例外型(…)` の形で書くか、その `└─` の子ノードに書く。

| 書き方 | 生成する引数 |
|---|---|
| `（例外型）を投げる`（子ノードなし） | 引数なし（`throw new XxxException();`） |
| `（例外型）(引数)を投げる` | 書かれた引数をそのまま使う（`IllegalArgumentException("不正な値")を投げる`） |
| 子ノード「エラーメッセージは … とする」 | 第1引数（メッセージ） |
| 子ノード「原因は … とする」 | 第2引数（`cause`） |

```
├─◇─count は負である
│        └─CheckedNumberExceptionを投げる
│              └─エラーメッセージは "不正な値" + count とする
```
```java
if (count < 0) {
    throw new CheckedNumberException("不正な値" + count);
}
```

次のように同じ行に書いても、同じコードになる。
```
├─◇─count は負である
│        └─CheckedNumberException("不正な値" + count)を発生させる
```

- 例外クラスの定義は、SPDに書かれていない限り**生成しない**。ワークスペースにも見つからない場合は、
  報告の【見つからない名前】に載せる（`## 0.8`）。
- 投げた例外が**検査例外**で、それを受ける `〇─catch:` がSPD内に無い場合は、
  囲んでいるメソッドの宣言に `throws` を補う（`## 9.6.6`）。
