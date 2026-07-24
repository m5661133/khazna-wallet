# سجل تقدّم تنفيذ نواة حِرز

الخطة: docs/superpowers/plans/2026-07-21-hirz-core.md
الفرع: feat/hirz-core

## الحالة
- Task 1: complete (commits 10f0801..a78ae26, review clean)
- Task 2: complete (commits a78ae26..7630893, review clean; Minor: unused hexToBytes in hashes_test — from plan)
- Task 3: complete (commits 7630893..e312391, review clean; Minor: string bits, split whitespace)
- Task 4: complete (commits e312391..b9cfd60, review clean; Minor: sublistView view-not-copy — TRACK across bip32)
- Task 5: complete (commits b9cfd60..0e543f3, review clean; fixed plan typo 715a2d + added non-hardened coverage; Minor: IL>=n guard deferred, uppercase H unsupported)
- Task 6: complete (commits 0e543f3..cca94cd, review clean; Minor: WIF tested by prefix/len not full value, num shadowing)
- Task 7: complete (commits cca94cd..90115c2, review clean; Minor: hex-encode dup x3, no input-length guards)
- Task 8: complete (commits 90115c2..f01e6e8, review clean)
- Task 9: complete (commits f01e6e8..2805d43, review clean)
- Task 10: complete (commits 2805d43..5f0a98d, review clean)
- Task 11: complete (commits 5f0a98d..8449c1b, review clean; Minor: ignore-vs-delete in test; NOTE: generateFromMnemonic no checksum validation — UI layer must validate)
- Task 12: complete (commits 8449c1b..410e278, review clean; Minor: guard is text-based, comment false-positive risk)

## المراجعة الشاملة والإصلاحات
- Final review: يحتاج إصلاحات → طُبّقت كلها
- I-1 checksum validation (b980fe5), I-3 input guards + I-4 WIF/hex values + I-8 num rename (4cfe595), I-6 BIP32 rare-key guard (e44d866)
- I-2 (قرار المستخدم: النواة تفرض المزج) — userEntropy يُمزَج داخلياً (0117738)
- الإجمالي: 58/58 اختبار ✅ · dart analyze نظيف · الخطة محدّثة (presetEntropy→userEntropy)
- المؤجَّل (دَين موثّق): bytesToHex مشترك، دعم H الكبير في المسار، تقوية الحارس النصّي، حرس مدى checkAnswer
