#pragma once
#define MIN_VALUE INT_MIN
#define MAX_VALUE INT_MAX
#define MAX_HEIGHT 21

template<typename T>
class SkipList
{
	struct node {
		T value;
		size_t height;
		node** nexts;
		node(T value, size_t height = MAX_HEIGHT);
		virtual ~node();
	};
	size_t num;
	node* min, * max;
	node* prevs[MAX_HEIGHT]{ 0 };
public:
	SkipList();
	virtual ~SkipList();
	size_t size() const;
	bool contains(T);
	void insert(T);
	void erase(T);
};

#include "skiplist.cpp"
typedef SkipList<int> skiplist;
