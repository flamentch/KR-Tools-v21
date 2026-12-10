# 4D conventions (shared)

Shared coding rules for 4D projects. A project's own `CLAUDE.md` adds the target 4D version and project-specific notes, and wins on conflict.

## Variable naming

Local variables and parameters get a type suffix:

| Type       | Suffix | Example      |
| ---------- | ------ | ------------ |
| Text       | `_t`   | `$name_t`    |
| Object     | `_ob`  | `$result_ob` |
| Integer    | `_l`   | `$count_l`   |
| Boolean    | `_b`   | `$found_b`   |
| Variant    | `_v`   | `$content_v` |
| Time       | `_h`   | `$start_h`   |
| Collection | `_co`  | `$items_co`  |
| Date       | `_d`   | `$birth_d`   |
| Real       | `_r`   | `$price_r`   |
| Blob       | `_bl`  | `$data_bl`   |
| Picture    | `_px`  | `$logo_px`   |
| Pointer    | `_pt`  | `$target_pt` |

<br>
Additional 4D variables:

| Type                 | Suffix | Example              |
| -------------------- | ------ | -------------------- |
| `4D.Folder`          | `_fl`  | `$folderSelected_fl` |
| `4D.File`            | `_fi`  | `$krStructure_fi`    |
| `4D.Session`         | `_se`  | `$session_se`        |
| `4D.FileHandle`      | `_fh`  | `$handle_fh`         |
| `4D.SMTPTransporter` | `_st`  | `$transporter_st`    |
| `4D.HTTPRequest`     | `_hr`  | `$request_hr`        |
| `4D.Function`        | `_fo`  | `$escapeXml_fo`      |

<br>
ORDA variables:

| Type             | Class                 | Suffix | Example            |
| ---------------- | --------------------- | ------ | ------------------ |
| Entity selection | `cs.<Table>Selection` | `_es`  | `$lineItemsVid_es` |
| Entity           | `cs.<Table>Entity`    | `_en`  | `$films_en`        |
<br>


Notes:
- Variable names are camelCase, followed by the type suffix: `$firstSheetName_t`, `$numberOfTopLinesToFreeze_l`, not `$first_sheet_name_t`. The only underscore is the one before the suffix.
- Applies to `#DECLARE` parameters too (`#DECLARE($ref_t : Text) : Variant`).
- Loop counters in new code: `$counter_l` for the top level, then `$counter2_l`, `$counter3_l` for each nested level.
- Existing loops that use plain `$i`, `$j`, `$k`, `$l` stay as they are; don't rename them unless asked.
- ORDA variables (see the ORDA table above):
  - Name = table name in camelCase, underscores dropped, for both `_es` and `_en` (an entity keeps the table name, not a singular): `cs.Line_Items_VidSelection` gives `$lineItemsVid_es`, `cs.FilmsEntity` gives `$films_en`.
  - A qualifier goes before the suffix: `$theaters_es`, `$webOrders_en`, `$filmDistributionsNotDropped_es`.
  - Several variables of the same type can share one `var` line: `var $rights_es; $rightsNotDropped_es : cs.RightsSelection`.
- Own classes (`cs.<YourClass>`, for example `cs.KR_AIConfig`): no suffix rule, decide per class and ask before inventing one.
- Other `4D.*` classes and any other type not listed above: no rule given yet, ask before inventing a suffix.

## Code style

- Use `#DECLARE` for parameters and return type, and `var` declarations at the top of the method.
- Keep the `If (False)` block with the method name and a signature comment.
- Method names always use underscores instead of spaces (`KR_OPEN_WINDOW`, not `KR_OPEN WINDOW`).
- Keep the `//%attributes = {}` first line.
- Comments in English.
- Object literals written over several lines: one property per line, and the closing `}` (with whatever follows it, such as `)`) on its own line. The last property ends with `\` and no `;`.

```4d
$items_co.push({\
	title: $films_en.Title; \
	amount: $filmsExpenses_en.Amount\
	})
```

## New method layout

Write new methods in this order:

1. The `//%attributes = {}` line, written by 4D.
2. `#DECLARE`, as the first line of code.
3. An empty line.
4. The `If (False)` block with the method name and a signature comment.
5. An empty line.
6. Any comments describing the method.
7. An empty line, then the `var` declarations and the code.

```4d
//%attributes = {}
#DECLARE($table_pt : Pointer; $form_t : Text)

If (False)
	KR_Method_Name  // ($table_pt : Pointer; $form_t : Text)
End if

// What the method does.

var $count_l : Integer
```

## Forms

Size of a new form (`.4DForm`):

- Use "Size based on: Set Size": top-level `width` and `height` in the form JSON. Never automatic size, and no `rightMargin` / `bottomMargin`.
- `width` = right edge of the right-most button + 20 px. `height` = bottom edge of the bottom-most button + 20 px. Compute the right edge as `left + width` and the bottom edge as `top + height` of those buttons.
- Set `windowMinWidth` and `windowMinHeight` to the same values.
- Buttons at the bottom right get `"sizingX": "move"` and `"sizingY": "move"`.

## Working rules

- When renaming variables, change only names, not logic.
- Don't change method names or signatures unless asked.
- After a change, say what was changed and note that it was not run in 4D unless it was tested.

## 4D documentation

Check these before relying on memory for a 4D command, class member or syntax. Use the pages for the project's 4D version (the `/21/` URLs below are for 4D 21; take the right version from the project's `CLAUDE.md`).

- Docs: https://developer.4d.com/docs/
- Language reference: https://developer.4d.com/docs/Concepts/quick-tour
- Commands (v21): https://developer.4d.com/docs/21/category/commands
- Class API reference (v21): https://developer.4d.com/docs/21/category/class-API-reference
