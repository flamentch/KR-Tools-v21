## KR Tools v21

Collection of 4D methods and forms.  
These are generic building blocks that are reused across various 4D applications.

Created and maintained by Christophe Flament, a long time 4D developer & Computer consultant at [Ponga Consulting, Inc](https://pongaconsulting.com) in New York.

Last updated: 2026-12-10

### Content

- Methods ( more to be added ):

  - [KR_Convert_TabDelimited_To_Xlsx](Project/Sources/Methods/KR_Convert_TabDelimited_To_Xlsx.4dm): converts tab delimited text into an .xlsx file. Options control the sheet name, header formatting, cell borders, frozen rows and columns, and whether to replace an existing file or show alerts. Returns an object with `success` and `errorMessage`.

  - [KR_Methods_SetCode](Project/Sources/Methods/KR_Methods_SetCode.4dm): rewrites the code of every method with `METHOD SET CODE`, so the .4dm files are saved according to the project's tokenization setting, and restores the date and time of each file.

  - [KR_PAGE_SETUP](Project/Sources/Methods/KR_PAGE_SETUP.4dm): applies the page settings (paper, orientation, scale) stored in a project form or table form. Replaces the removed `_O_PAGE SETUP` command.

### Note

- Project requires 4D v21.
- Open `Project/KR_Tools_v21.4DProject` with 4D to use it.
- Copy the methods and forms you need into your own project, or use this project as a base for a component.
- Coding rules for methods and forms: see [CONVENTIONS.md](CONVENTIONS.md).

### Contact

Christophe Flament  
Ponga Consulting, Inc  
Web: [https://pongaconsulting.com](https://pongaconsulting.com)  
Email: [christophe.flament@pongaconsulting.com](mailto:christophe.flament@pongaconsulting.com)
