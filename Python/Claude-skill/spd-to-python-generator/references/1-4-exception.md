### 1.4 例外処理（`〇`）

例外処理は `〇─try:`・`〇─except:`・`〇─else:`・`〇─finally:` の枝を同じ縦線の上に並べて書き、それぞれの処理は子ノードに書く。

| SPDの書き方 | 生成するPython |
|---|---|
| `〇─try:`（右が空） | `try:` |
| `〇─try: with＋リソース`（言葉で書いても式で書いてもよい） | `try:` の中に `with` 文を置く（パターンB） |
| `〇─except: 例外クラス 変数` | `except 例外クラス as 変数:`（SPDには `as` を書かない） |
| `〇─except: 例外クラス`（変数を省く） | `except 例外クラス as error:`（`as error` を補う） |
| `〇─except:`（右が空） | ファイル入出力の `try` では `SKILL.md` 第8章の例外（下記）、それ以外は `except Exception as error:` |
| `〇─except: (例外クラスA, 例外クラスB) 変数` | `except (例外クラスA, 例外クラスB) as 変数:`（変数を省けば `as error` を補う） |
| `〇─else:` | `else:`（例外が起きなかったときの処理） |
| `〇─finally:` | `finally:` |

- **変数名はSPDのとおりに使う**（`e` と書かれていれば `as e`。`error` に読み替えない）。
- `〇─except:` の右が空で、`try` の中でファイルを読み書きする場合は、次の例外を捕捉する。
  - テキスト入力：`(OSError, UnicodeDecodeError)`。テキスト出力：`(OSError, UnicodeEncodeError)`。入力と出力の両方を行う場合は `(OSError, UnicodeDecodeError, UnicodeEncodeError)`。
  - `csv` モジュールを使う場合は、さらに `csv.Error` を加える。
- `〇─except:` の枝は複数並べてよい。SPDの順に `except` 節を並べる。
- **全角と半角は区別しない。** `〇─try：`・`〇─except：（OSError，UnicodeDecodeError）　e` のように、コロン・カッコ・区切りのスペースが全角でも同じに読む。
- **旧記法も使える。** コロンの無い `〇─try` は `〇─try:` と同じに読む。`〇─except 例外クラス as e:`（`as` とコロンを書く形）は、`〇─except: 例外クラス e` と同じに読む。
- 例外を発生させるときの動詞は「発生させる」「投げる」のどちらでもよい。メッセージは同じ行に `ValueError("…")を発生させる` と書いても、子ノードに「エラーメッセージは … とする」と書いてもよい（どちらも `raise ValueError("…")`）。

#### 1.4.1 パターンA：try / except / finally

```text
└─ 〇─try:
     │   └─ 通常処理
     〇─except: (OSError, UnicodeDecodeError) error
     │    └─ "ファイル入力エラー"と表示する
     〇─finally:
          └─ "処理を終わります"と表示する
```

```python
try:
    通常処理
except (OSError, UnicodeDecodeError) as error:
    print("ファイル入力エラー")
finally:
    print("処理を終わります")
```

#### 1.4.2 パターンB：with文を含むtry

```text
└─ 〇─try: with文で、pathの入力用ファイルオブジェクトをfile_objにセットする
     │   └─ ↻─ for: line ← file_obj
     │             └─ lineをコンソールに表示する
     〇─except: (OSError, UnicodeDecodeError) error
          └─ "ファイル入力エラー"と表示する
```

```python
try:
    with path.open("r", encoding="utf-8") as file_obj:
        for line in file_obj:
            print(line, end="")
except (OSError, UnicodeDecodeError) as error:
    print("ファイル入力エラー")
```
