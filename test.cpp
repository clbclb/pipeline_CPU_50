#include <bits/stdc++.h>

void random_test() {
	std::string cmd;
	for (int i = 0; i < 100; i++) {
		std::cout << "run on test " << i << " : ";
		
		std::string code_name = ".\\mips-asm-test-master\\random-asms\\code_" + std::to_string(i) + ".txt";
		std::string target_name = "mips.in";
		cmd = "copy " + code_name + " " + target_name;
		system(cmd.c_str());
		
		code_name = ".\\mips-asm-test-master\\random-asms\\mars_" + std::to_string(i) + ".out";
		target_name = "mips.ans";
		cmd = "copy " + code_name + " " + target_name;
		system(cmd.c_str());
		
		code_name = ".\\mips-asm-test-master\\random-asms\\test_" + std::to_string(i) + ".asm";
		target_name = "mips.asm";
		cmd = "copy " + code_name + " " + target_name;
		system(cmd.c_str());
		
		system("run.bat");
		
		std::ifstream fin("mips.out"), fin2("mips.ans");
		std::vector<std::string> a, b;
		std::string now;
		while (std::getline(fin, now)) {
			if (now.size() && now[0] == '@') {
				a.push_back(now);
			}
		}
		while (std::getline(fin2, now)) {
			if (now.size() && now[0] == '@') {
				b.push_back(now);
			}
		}
		
		if (b.size() > a.size()) {
			std::cout << "wa\n"; break;
		}
		
		for (int j = 0; j < b.size(); j++) {
			if (a[j] != b[j]) {
				std::cout << a[j] << " " << b[j] << "\n";
				std::cout << "wa on line " << j << "\n"; 
				system("grab.exe > code_with_line.txt");
				exit(0);
			}
		}
//		assert(b.size() > 100); 
		std::cout << "ac\n";
	}
}

std::vector<std::string> testname;
std::vector<int> output;

void real_test(std::string name) {
	std::string cmd;
	std::string code_name = ".\\mips-asm-test-master\\" + name;
	std::string target_name = "mips.asm";
	cmd = "copy " + code_name + " " + target_name;
	system(cmd.c_str());
	system("java -jar Mars4_5.jar dump .text HexText mips.in a nc mc CompactDataAtZero mips.asm");
	system("run.bat");
	
	std::ifstream fin("mips.out");
	std::string now;
	int ret = -1;
	while (std::getline(fin, now)) {
		if (!now.size()) continue;
		bool flag = 1;
		int t = 0;
		for (auto c : now) {
			if (c == ' ' || c == '\n') {} 
			else if ('0' <= c && c <= '9') t = t * 10 + c - '0';
			else { flag = 0; break; }
		}
		if (flag) ret = t; 
	}
	assert(ret != -1);
	output.push_back(ret);
	testname.push_back(name);
}

int main() {
//	random_test(); //需要修改mips_tb.v的循环次数，循环太多就会爆，因为随机测试里面有一堆死循环 

	real_test("add-1.asm");
	real_test("add-2.asm");
	real_test("add-4.asm");
	real_test("add-8.asm");
	real_test("floyd.asm");
	real_test("gcd-hardmul.asm");
	real_test("gcd-softmul.asm");
	real_test("lfsr.asm");
	real_test("pointer-chasing.asm");
	
	const int answer[] = {
		49995000,
		49995000,
		49995000,
		49995000,
		1314,
		1,
		1,
		1431655935,
		1040
	};
	
	for (int i = 0; i < output.size(); i++) {
		std::cout << testname[i] << " : my output is " << output[i] << " ; answer is " << answer[i] << " ";
		if (output[i] == answer[i]) std::cout << "ac\n";
		else std::cout << "wa\n";
	}
}
