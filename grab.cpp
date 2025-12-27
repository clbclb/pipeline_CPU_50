#include <bits/stdc++.h>

int main() {
	std::ifstream fin("mips.asm");
	std::string now;
	int line = 0x3000;
	while (std::getline(fin, now)) {
		bool flag = 0;
		if (now.size() && 'a' <= now[0] && now[0] <= 'z') {
			flag = 1;
			for (auto c : now) if (c == '.' || c == ':') {flag = 0; break;}
		}
		if (flag) {
			printf("%x: ", line);
			std::cout << now << "\n";
			line += 4;
		}
	}
}
