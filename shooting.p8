pico-8 cartridge // http://www.pico-8.com
version 16
__lua__

function _init()
  -- 自機の位置
  px = 64
  py = 100

  -- 弾のリスト（テーブル＝箱にしまった値のリスト）
  bullets = {}

  -- 敵のリスト
  enemies = {}
  etimer = 0

  -- 背景の星を25個作る
  stars = {}
  for i = 1, 25 do
    add(stars, {x=rnd(128), y=rnd(128), s=1+rnd(2)})
  end

  score = 0
  gameover = false
end

function _update()
  -- ゲームオーバー中はZキーでリスタート
  if gameover then
    if btnp(4) or btnp(5) then _init() end
    return
  end

  -- 自機を矢印キーで動かす
  if btn(0) and px > 5   then px -= 1.5 end  -- 左
  if btn(1) and px < 123 then px += 1.5 end  -- 右
  if btn(2) and py > 5   then py -= 1.5 end  -- 上
  if btn(3) and py < 123 then py += 1.5 end  -- 下

  -- Zキーで弾を撃つ
  if btnp(4) then
    add(bullets, {x=px, y=py-6})
  end

  -- 弾を上に動かす
  for b in all(bullets) do
    b.y -= 4
    if b.y < 0 then del(bullets, b) end
  end

  -- 一定間隔で敵を上から出す
  etimer += 1
  if etimer >= 45 then
    etimer = 0
    add(enemies, {x=8+rnd(112), y=-8, s=0.8+rnd(1.2)})
  end

  -- 敵を下に動かす
  for e in all(enemies) do
    e.y += e.s
    if e.y > 136 then del(enemies, e) end
    -- 自機と当たったらゲームオーバー
    if abs(e.x-px) < 6 and abs(e.y-py) < 6 then
      gameover = true
    end
  end

  -- 弾と敵が当たったら両方消してスコアを増やす
  for b in all(bullets) do
    for e in all(enemies) do
      if abs(b.x-e.x) < 6 and abs(b.y-e.y) < 6 then
        del(bullets, b)
        del(enemies, e)
        score += 10
        break
      end
    end
  end

  -- 星をスクロールさせる（背景）
  for s in all(stars) do
    s.y += s.s
    if s.y > 128 then
      s.y = 0
      s.x = rnd(128)
    end
  end
end

function _draw()
  cls(0) -- 画面を黒くクリアする

  -- 星を白い点で描く
  for s in all(stars) do
    pset(s.x, s.y, 7)
  end

  -- ゲームオーバー画面
  if gameover then
    print("game over!", 40, 52, 8)
    print("score:"..score, 44, 64, 7)
    print("press z to retry", 26, 80, 6)
    return
  end

  -- 自機を三角形の宇宙船として描く
  line(px,   py-6, px-5, py+4, 12) -- 左辺（水色）
  line(px,   py-6, px+5, py+4, 12) -- 右辺
  line(px-5, py+4, px+5, py+4, 12) -- 底辺
  -- エンジンの炎
  line(px-2, py+4, px,   py+8, 9)
  line(px+2, py+4, px,   py+8, 9)

  -- 弾を緑の縦線で描く
  for b in all(bullets) do
    line(b.x, b.y, b.x, b.y+3, 10)
  end

  -- 敵（UFO）を赤い丸で描く
  for e in all(enemies) do
    circfill(e.x, e.y, 5, 8)
    circfill(e.x, e.y, 2, 7)
  end

  -- スコアを左上に表示
  print("score:"..score, 1, 1, 7)
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
