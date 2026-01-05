#include <iostream>
#include <fstream>
#include <cstring>
#include <vector>
#include <chrono>
#include <execution>

using namespace std;
using namespace chrono;

long f22() {
    fstream file("p022_names.txt");
    file.seekg(0, ios_base::end);
    long f_size = file.tellg();
    char data[f_size];
    file.seekg(0);
    file.read(data, f_size);
    file.close();

    int bucket_num = 2, bucket_size = 'Z' - 'A' + 1, l = 1;
    for (int i = 0; i < bucket_num; ++i) l *= bucket_size;
    vector<vector<char *>> names(l);
    auto delims = "\",";
    for (auto token = strtok(data, delims); token; token = strtok(nullptr, delims)) {
        long ind = bucket_num ? token[0] - 'A' : 0;
        for (int i = 1; i < bucket_num; ++i)
            ind = ind * bucket_size + (token[i] - 'A');
        names[ind].push_back(token);
    }

    auto strptr_sort = [&](auto &s1, auto &s2) {
        char *i1 = s1, *i2 = s2;
        for (i1 += bucket_num, i2 += bucket_num; *i1 && *i2 && *i1 == *i2; ++i1, ++i2);
        return *i1 < *i2;
    };
    auto bucket_sort = [&](auto &bucket) {
        std::sort(begin(bucket), end(bucket), strptr_sort);
    };
    for_each(execution::par_unseq, begin(names), end(names), bucket_sort);

    long count = 0, sum = 0;
    for (auto &bucket : names)
        for (auto &name : bucket) {
            long str_val = 0;
            for (auto i = name; *i; ++i) str_val += *i - 'A' + 1;
            sum += ++count * str_val;
        }
    return sum;
}

int main() {
    const int num = 1 << 10;
    auto (*func)(){f22};
    auto res = func();
    system_clock::time_point start, stop;

    start = system_clock::now();
    for (int i = 0; i < num; ++i) func();
    stop = system_clock::now();

    cout << res << " (" << duration_cast<microseconds>((stop - start) / num).count() << "us)" << endl;
    return 0;
}

/*
setxkbmap hu
sudo add-apt-repository universe -y
sudo add-apt-repository multiverse -y
sudo apt install virtualbox-guest-x11 -y
sudo VBoxClient --clipboard
sudo VBoxClient --draganddrop
sudo VBoxClient --vmsvga

sudo apt install python3-pip python3-testresources gettext librsync-dev libcairo2-dev libgirepository1.0-dev libicu-dev -y
sudo apt full-upgrade -y
sudo pip3 list -o --format=freeze | cut -d = -f 1 | xargs -n1 sudo pip3 install -U
sudo pip3 uninstall setuptools #// törli az /usr/local/lib/python3.9/dist-packages -ből
sudo pip3 uninstall setuptools #// törli az /usr/lib/python3/dist-packages -ből
sudo pip3 install setuptools==51.3.3 #// utolsó easy_install-os verzió
sudo pip3 list -o --format=freeze | cut -d = -f 1 | xargs -n1 sudo python3 /usr/local/lib/python3.9/dist-packages/easy_install.py -U
sudo pip3 uninstall setuptools
sudo pip3 uninstall setuptools
sudo pip3 install -U setuptools
echo 3 | sudo tee /proc/sys/vm/drop_caches
*/
