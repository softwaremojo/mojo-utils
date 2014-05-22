/*
   From Dmitry Mozzherin's damerau-levenshtein gem
   https://github.com/GlobalNamesArchitecture/damerau-levenshtein
 */
#include "ruby.h"

VALUE DamerauLevenshtein = Qnil;

void Init_damerau_levenshtein();

VALUE method_damerau_levenshtein(VALUE self, VALUE _s, VALUE _t, VALUE _block_size, VALUE _max_distance);

void Init_damerau_levenshtein() {
  DamerauLevenshtein = rb_define_module("DamerauLevenshtein");
  rb_define_method(DamerauLevenshtein, "damerau_levenshtein", method_damerau_levenshtein, 4);
}

VALUE method_damerau_levenshtein(VALUE self, VALUE _s, VALUE _t, VALUE _block_size, VALUE _max_distance) {
  VALUE *sv = RARRAY_PTR(_s);
  VALUE *tv = RARRAY_PTR(_t);

  int i, i1, j, j1, k;
  int half_sl, half_tl;
  int cost, *d, distance;
  int del, ins, sub, tr;
  int block;
  int stop_execution = 0;
  int min = 0;
  int current_distance = 0;
  int pure_levenshtein = 0;
  int block_size = NUM2INT(_block_size);
  int max_distance = NUM2INT(_max_distance);
  int sl = (int) RARRAY_LEN(_s);
  int tl = (int) RARRAY_LEN(_t);
  int s[sl];
  int t[tl];

  if (!block_size) {
    pure_levenshtein = 1;
    block_size = 1;
  }

  if (!sl) {
    return INT2NUM(tl);
  }

  if (!tl) {
    return INT2NUM(sl);
  }

  if (sl == 1 && tl == 1 && sv[0] != tv[0]) {
    return INT2NUM(1);
  }

  for (i = 0; i < sl; i++) {
    s[i] = NUM2INT(sv[i]);
  }

  for (i = 0; i < tl; i++) {
    t[i] = NUM2INT(tv[i]);
  }

  sl++;
  tl++;

  d = malloc(sizeof(int) * sl * tl);

  for (i = 0; i < tl; i++) {
    d[i * sl] = i;
  }

  for (i = 1; i < sl; i++) {
    d[i] = i;

    if (stop_execution) {
      break;
    }

    current_distance = 10000;

    for (j = 1; j < tl; j++) {
      cost = 1;
      if (s[i - 1] == t[j - 1]) {
        cost = 0;
      }

      half_sl = (sl - 1) / 2;
      half_tl = (tl - 1) / 2;

      block = block_size < half_sl || half_sl == 0 ? block_size : half_sl;
      block = block      < half_tl || half_tl == 0 ? block      : half_tl;

      while (block > 0) {
        int swap1 = 1;
        int swap2 = 1;

        i1 = i - (block * 2);
        j1 = j - (block * 2);

        for (k = i1; k < i1 + block; k++) {
          if (s[k] != t[k + block]) {
            swap1 = 0;
            break;
          }
        }

        for (k = j1; k < j1 + block; k++) {
          if (t[k] != s[k + block]) {
            swap2 = 0;
            break;
          }
        }

        del = d[j * sl + i - 1] + 1;
        ins = d[(j - 1) * sl + i] + 1;
        min = del;

        if (ins < min) {
          min = ins;
        }

        if (pure_levenshtein == 0 && i >= block && j >= block && swap1 && swap2) {
          tr = d[(j - block * 2) * sl + i - block * 2] + cost + block - 1;
          if (tr < min) {
            min = tr;
          }
          block = 0;
        } else if (block == 1) {
          sub = d[(j - 1) * sl + i - 1] + cost;
          if (sub < min) {
            min = sub;
          }
        }
        block--;
      }
      d[j * sl + i] = min;
      if (current_distance > d[j * sl + i]) {
        current_distance = d[j * sl + i];
      }
    }
    if (current_distance > max_distance) {
      stop_execution = 1;
    }
  }

  distance = d[sl * tl - 1];

  if (stop_execution) {
    distance = current_distance;
  }

  free(d);
  return INT2NUM(distance);
}
