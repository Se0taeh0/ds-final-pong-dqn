all: pong_dqn pong_game
pong_dqn: src/pong_dqn.c
	gcc -O2 -Wall -o $@ $< -lm

# ---- 게임 (터미널): v2 모델 + 랭킹. ./pong_game ----
GAME_DEPS = src/pong_core.h src/pong_dqn_v2.c src/ranking.c src/ranking.h
pong_game: src/pong_game.c $(GAME_DEPS)
	gcc -O2 -Wall -DPRED -o $@ src/pong_game.c src/ranking.c -lm
game: pong_game
.PHONY: game
gradcheck: src/pong_dqn.c
	gcc -O2 -DREAL=double -o pong_dqn_dbl $< -lm && ./pong_dqn_dbl gradcheck

gradcheck-full: src/gradcheck_full.c src/pong_dqn.c
	gcc -O2 -o gradcheck_full src/gradcheck_full.c -lm && ./gradcheck_full

# ---- v2: 착지 예측 입력(PRED) + 포텐셜 shaping ----
pong_dqn_v2: src/pong_dqn_v2.c
	gcc -O2 -Wall -DPRED -o $@ $< -lm
gradcheck-v2: src/pong_dqn_v2.c
	gcc -O2 -DREAL=double -DPRED -o pong_dqn_v2_dbl $< -lm && ./pong_dqn_v2_dbl gradcheck
select-model: tools/select_model.c src/pong_dqn_v2.c
	gcc -O2 -DPRED -o select_model tools/select_model.c -lm
difficulty: tools/difficulty.c src/pong_dqn_v2.c
	gcc -O2 -DPRED -o difficulty tools/difficulty.c -lm && ./difficulty

# ---- 랭킹 TOP 10 모듈 테스트 ----
ranking-test: tools/ranking_test.c src/ranking.c src/ranking.h
	gcc -O2 -Wall -Wextra -o ranking_test tools/ranking_test.c src/ranking.c && ./ranking_test
