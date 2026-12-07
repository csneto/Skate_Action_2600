# Catálogo de sprites históricos

Seis poses implementadas: 0 e 1 movimento; 2 subida; 3 descida; 4 suspensão; 5 introdução. Abaixo estão as atribuições literais originais, não bitmaps Atari. As dimensões declaradas de objetos nem sempre correspondem ao comprimento das strings.

## Personagem, títulos e objetos auxiliares — sticker_man.h
```cpp
char** sticker;
char** titulo;
char **subtitulo;
char **objeto;

void sticker_man(int pos) {
	switch (pos) {
	case 0: 
sticker[0] = "   O  ";
sticker[1] = "  /|\\ ";
sticker[2] = "\\_/_\\_";
sticker[3] = " o  o ";
sticker[4] = "      ";
		 break;

	case 1: 
sticker[0] = "   O  ";
sticker[1] = "  /|` ";
sticker[2] = "\\_//__";
sticker[3] = " o  o ";
sticker[4] = "      ";
		 break;

	case 2: 
sticker[0] = "   O/ ";
sticker[1] = "  /|_ ";
sticker[2] = "  / __";
sticker[3] = "\\_--o ";
sticker[4] = " o    ";
		 break;

	case 3: 
sticker[0] = "  \\O  "; 
sticker[1] = "  _|\\ ";
sticker[2] = "\\_  \\ ";
sticker[3] = " o--__";
sticker[4] = "    o ";
		 break;

	case 4:
sticker[0] = "  \\O/ ";
sticker[1] = "   |  ";
sticker[2] = "\\_/_\\_";
sticker[3] = " o  o ";
sticker[4] = "      ";
		 break;

	case 5:
sticker[0] = "  \\O/ ";
sticker[1] = "   |  ";
sticker[2] = "  / \\ ";
sticker[3] = "\\_____";
sticker[4] = " o  o ";
		 break;

	}
}

void print_titulo (void) {
titulo[0]="      ___           ___           ___                         ___     ";
titulo[1]="     /  /\\         /  /\\         /  /\\          ___          /  /\\    ";
titulo[2]="    /  /::\\       /  /:/        /  /::\\        /__/\\        /  /::\\   ";
titulo[3]="   /__/:/\\:\\     /  /:/        /  /:/\\:\\       \\  \\:\\      /  /:/\\:\\  ";
titulo[4]="  _\\_ \\:\\ \\:\\   /  /::\\____   /  /::\\ \\:\\       \\__\\:\\    /  /::\\ \\:\\ ";
titulo[5]=" /__/\\ \\:\\ \\:\\ /__/:/\\:::::\\ /__/:/\\:\\_\\:\\      /  /::\\  /__/:/\\:\\ \\:\\";
titulo[6]=" \\  \\:\\ \\:\\_\\/ \\__\\/~|:|~~~~ \\__\\/  \\:\\/:/     /  /:/\\:\\ \\  \\:\\ \\:\\_\\/";
titulo[7]="  \\  \\:\\_\\:\\      |  |:|          \\__\\::/     /  /:/__\\/  \\  \\:\\ \\:\\  ";
titulo[8]="   \\  \\:\\/:/      |  |:|          /  /:/     /__/:/        \\  \\:\\_\\/  ";
titulo[9]="    \\  \\::/       |__|:|         /__/:/      \\__\\/          \\  \\:\\    ";
titulo[10]="     \\__\\/         \\__\\|         \\__\\/                       \\__\\/    ";
}

void print_titulo2 (void) {
titulo[0]="      ___           ___           ___           ___           ___     ";
titulo[1]="     /\\  \\         /\\__\\         /\\  \\         /\\  \\         /\\  \\    ";
titulo[2]="    /::\\  \\       /:/  /        /::\\  \\        \\:\\  \\       /::\\  \\   ";
titulo[3]="   /:/\\ \\  \\     /:/__/        /:/\\:\\  \\        \\:\\  \\     /:/\\:\\  \\  ";
titulo[4]="  _\\:\\~\\ \\  \\   /::\\__\\____   /::\\~\\:\\  \\       /::\\  \\   /::\\~\\:\\  \\ ";
titulo[5]=" /\\ \\:\\ \\ \\__\\ /:/\\:::::\\__\\ /:/\\:\\ \\:\\__\\     /:/\\:\\__\\ /:/\\:\\ \\:\\__\\";
titulo[6]=" \\:\\ \\:\\ \\/__/ \\/_|:|~~|~    \\/__\\:\\/:/  /    /:/  \\/__/ \\:\\~\\:\\ \\/__/";
titulo[7]="  \\:\\ \\:\\__\\      |:|  |          \\::/  /    /:/  /       \\:\\ \\:\\__\\  ";
titulo[8]="   \\:\\/:/  /      |:|  |          /:/  /     \\/__/         \\:\\ \\/__/  ";
titulo[9]="    \\::/  /       |:|  |         /:/  /                     \\:\\__\\    ";
titulo[10]="     \\/__/         \\|__|         \\/__/                       \\/__/    ";
}

void print_subtitulo (void) {
subtitulo[0]="_______      __________              ";
subtitulo[1]="___    |_______  /___(_)____________ ";
subtitulo[2]="__  /| |  ___/  __/_  /_  __ \\_  __ \\";
subtitulo[3]="_  ___ / /__ / /_ _  / / /_/ /  / / /";
subtitulo[4]="/_/  |_\\___/ \\__/ /_/  \\____//_/ /_/ ";
}

void print_objetos (int pos) {
		switch (pos) {
	case 0: 
objeto[0]= " ____     _____________          ";
objeto[1]= " |==|____/_____________\\___     ";
objeto[2]= " |==/UUUU|.---.---.---.|UUU\\    ";
objeto[3]= " |=/UUUUU||___|___|___||UUUU\\   ";
objeto[4]= " |/UUUUUU||___|___|___||UUUUU\\  ";
objeto[5]= " /UUUUUUU¨=============¨UUUUUU\\ ";
objeto[6]= "/UUUUUUUUUUUUUUUUUUUUUUUUUUUUUU\\";
objeto[7]= "|¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨| ";
objeto[8]= "|== ===  = =  ==   ==  == =  ==| ";
objeto[9]= "|= _______________ =  _______ =| ";
objeto[10]="|=|:::|:::|:::|:::| =|.-----.|=| ";
objeto[11]="|=|^^^|^^^|^^^|^^^|1O|||_|_|||=| ";
objeto[12]="|=|---+---+---+---| =|||_|_|||=| ";
objeto[13]="|=|   |   |   |   |= ||     ||=| ";
objeto[14]="|=|___|___|___|___| =|| == O||=| ";
objeto[15]="|=¨¨¨¨¨o&,@%8o¨¨¨¨¨ ¨||     ||=| ";
objeto[16]="|= =.o%&hjw8@&o.== ==||_____||=| ";
objeto[17]="¨¨¨¨|__________|¨¨¨¨¨/_______\\¨  ";
		 break;

	case 1: 
objeto[0]= "/)__/) ";
objeto[1]= "(=':'=)";
objeto[2]= "(')_(')";
		 break;

	case 2:
objeto[0]= " ____";
objeto[1]= "(    )";
objeto[2]= " ----";

		 break;
		}
		}
```

## Obstáculos e moeda — Obstaculos.cpp (atribuições)
```cpp
		obstaculo[0]= " ____ ";
		obstaculo[1]= "(    )";
		obstaculo[2]= " ---- ";
		obstaculo[0]= " /\\   ";
		obstaculo[1]= "/  \\  ";
		obstaculo[2]= "   /\\ ";
		obstaculo[3]= "  /  \\";
		obstaculo[0]= " .-. ";
		obstaculo[1]= "| $ |";
		obstaculo[2]= " '-' ";
```

## Casa e nuvens — Paisagem.cpp (atribuições)
```cpp
		obstaculo[0]= "               (_)                ";
		obstaculo[1]= "       ________[_]________        ";
		obstaculo[2]= "      /\\        ______    \\       ";
		obstaculo[3]= "     //_\\       \\    /\\    \\      ";
		obstaculo[4]= "    //___\\       \\__/  \\    \\     ";
		obstaculo[5]= "   //_____\\       \\ |[]|     \\    ";
		obstaculo[6]= "  //_______\\       \\|__|      \\   ";
		obstaculo[7]= " /XXXXXXXXXX\\                  \\  ";
		obstaculo[8]= "/_I_II  I__I_\\__________________\\ ";
		obstaculo[9]= "  I_I|  I__I_____[]_|_[]_____I    ";
		obstaculo[10]="  I_II  I__I_____[]_|_[]_____I   ";
		obstaculo[11]="  I II__I  I     XXXXXXX     I   ";
		obstaculo[0]= "    _,---.  ";
		obstaculo[1]= " ,-'      ) ";
		obstaculo[2]= "(          )";
		obstaculo[3]= " `-.__, -'  ";
		obstaculo[0]= "     ,--._,---. ";
		obstaculo[1]= "   _(_,-'      )";
		obstaculo[2]= " ,'  (        ) ";
		obstaculo[3]= "(     `--._,-'  ";
		obstaculo[4]= " `--.__,-'      ";
```
