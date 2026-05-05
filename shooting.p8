pico-8 cartridge // http://www.pico-8.com
version 16
__lua__

function _init()
  px = 64
  py = 100

  bullets = {}
  enemies = {}
  etimer = 0

  -- ボス関連
  boss = nil
  boss_bullets = {}
  boss_cleared = false
  clear_msg_timer = 0

  -- 連射制限タイマー
  fire_timer = 0

  -- 背景の星
  stars = {}
  for i = 1, 25 do
    add(stars, {x=rnd(128), y=rnd(128), s=1+rnd(2)})
  end

  score = 0
  gameover = false
end

function _update()
  if gameover then
    if btnp(4) or btnp(5) then _init() end
    return
  end

  -- 自機を動かす
  if btn(0) and px > 5   then px -= 1.5 end
  if btn(1) and px < 123 then px += 1.5 end
  if btn(2) and py > 5   then py -= 1.5 end
  if btn(3) and py < 123 then py += 1.5 end

  -- Zキーで弾を撃つ（15フレームに1発まで）
  if fire_timer > 0 then fire_timer -= 1 end
  if btn(4) and fire_timer <= 0 then
    add(bullets, {x=px, y=py-6})
    fire_timer = 15
  end

  -- 自機の弾を動かす
  for b in all(bullets) do
    b.y -= 4
    if b.y < 0 then del(bullets, b) end
  end

  -- スコアが100になったらボス登場
  if score >= 100 and boss == nil and not boss_cleared then
    enemies = {}
    boss = {
      x=64, y=20,
      hp=20, maxhp=20,
      dir=1, spd=0.8,
      btimer=0
    }
  end

  if boss ~= nil then
    -- ボスの左右移動
    boss.x += boss.spd * boss.dir
    if boss.x > 110 then boss.dir = -1 end
    if boss.x < 18  then boss.dir =  1 end

    -- 40フレームごとに5方向へ弾幕を撃つ
    boss.btimer += 1
    if boss.btimer >= 40 then
      boss.btimer = 0
      for i = 0, 4 do
        local a = 0.19 + i * 0.03
        add(boss_bullets, {
          x=boss.x, y=boss.y+10,
          vx=cos(a)*1.5, vy=-sin(a)*1.5
        })
      end
    end

    -- 自機の弾がボスに当たる
    for b in all(bullets) do
      if boss ~= nil and abs(b.x-boss.x) < 14 and abs(b.y-boss.y) < 10 then
        del(bullets, b)
        boss.hp -= 1
        if boss.hp <= 0 then
          boss = nil
          boss_cleared = true
          boss_bullets = {}
          clear_msg_timer = 180
          score += 100
        end
        break
      end
    end

  else
    -- ボスがいないときはザコ敵を出す
    etimer += 1
    if etimer >= 45 then
      etimer = 0
      add(enemies, {x=8+rnd(112), y=-8, s=0.8+rnd(1.2)})
    end

    for e in all(enemies) do
      e.y += e.s
      if e.y > 136 then del(enemies, e) end
      if abs(e.x-px) < 6 and abs(e.y-py) < 6 then
        gameover = true
      end
    end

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
  end

  -- ボスの弾を動かす・自機との当たり判定
  for bb in all(boss_bullets) do
    bb.x += bb.vx
    bb.y += bb.vy
    if bb.y > 136 or bb.x < -4 or bb.x > 132 then
      del(boss_bullets, bb)
    end
    if abs(bb.x-px) < 5 and abs(bb.y-py) < 5 then
      gameover = true
    end
  end

  -- 星をスクロール
  for s in all(stars) do
    s.y += s.s
    if s.y > 128 then
      s.y = 0
      s.x = rnd(128)
    end
  end
end

function _draw()
  cls(0)

  -- 星
  for s in all(stars) do
    pset(s.x, s.y, 7)
  end

  if gameover then
    print("game over!", 40, 52, 8)
    print("score:"..score, 44, 64, 7)
    print("press z to retry", 26, 80, 6)
    return
  end

  -- 自機（三角形の宇宙船）
  line(px,   py-6, px-5, py+4, 12)
  line(px,   py-6, px+5, py+4, 12)
  line(px-5, py+4, px+5, py+4, 12)
  line(px-2, py+4, px,   py+8, 9)
  line(px+2, py+4, px,   py+8, 9)

  -- 自機の弾（緑）
  for b in all(bullets) do
    line(b.x, b.y, b.x, b.y+3, 10)
  end

  -- ザコ敵（赤いUFO）
  for e in all(enemies) do
    circfill(e.x, e.y, 5, 8)
    circfill(e.x, e.y, 2, 7)
  end

  -- ボス本体
  if boss ~= nil then
    -- 胴体（紫の大きな四角）
    rectfill(boss.x-14, boss.y-8,  boss.x+14, boss.y+8,  2)
    -- 上部（砲塔っぽく）
    rectfill(boss.x-8,  boss.y-13, boss.x+8,  boss.y-8,  2)
    -- 目（赤い丸2つ）
    circfill(boss.x-5,  boss.y,    3, 8)
    circfill(boss.x+5,  boss.y,    3, 8)

    -- HPバー（画面上部中央）
    rectfill(44, 8, 84,                    12, 1)
    rectfill(44, 8, 44+flr(boss.hp/boss.maxhp*40), 12, 8)
    print("boss hp", 46, 14, 8)
  end

  -- ボスの弾（黄色の丸）
  for bb in all(boss_bullets) do
    circfill(bb.x, bb.y, 2, 10)
  end

  -- ボスクリア後のメッセージ（3秒間だけ表示）
  if clear_msg_timer > 0 then
    clear_msg_timer -= 1
    print("boss cleared! +100", 20, 20, 10)
  end

  print("score:"..score, 1, 1, 7)
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
