# 1. theme.scss

/*-- scss:rules --*/ 구역 맨 아래에 붙여넣는다. 기존 .pi-* 규칙은 건드리지 않는다.

```scss
/* 학생 프로필 — 사진을 왼쪽에 띄우고 글이 옆과 아래를 감싸고 흐른다 */
.student-profile {
  margin-bottom: 2.1rem;
  line-height: 1.62;
}

.student-profile > p:first-of-type {
  float: left;
  margin: 0.25rem 1.4rem 0.5rem 0;
}

.student-profile img {
  display: block;
  width: 150px;
  height: 190px;
  max-width: none;
  object-fit: cover;
  object-position: center center;
  border-radius: 4px;
}

/* 다음 사람이 앞사람 사진 옆으로 올라붙지 않게 막는다 */
.student-profile::after {
  content: "";
  display: table;
  clear: both;
}

.student-profile strong:first-of-type {
  font-size: 1.05rem;
}

@media (max-width: 576px) {
  .student-profile > p:first-of-type {
    float: none;
    margin: 0 0 0.8rem 0;
  }
}
```


# 2. people.qmd

`<hr class="people-rule">` 아래의 `[]{.eyebrow}Graduate Students` 부터 주석 처리된
`.student-profile` 예시 블록까지를 전부 지우고, 아래로 교체한다.

소속이 학부연구생이면 아래 제목이 맞다. 대학원생이 들어오면 Graduate Students
섹션을 따로 만들어 위에 둔다.

```markdown
[]{.eyebrow}Undergraduate Researchers

::: {.student-profile}
![](images/cheon-yeongho.jpg)

**Cheon Yeongho 천영호** joined CWER Lab in 2026 as an undergraduate researcher.
한 사람당 서너 문장. 전공과 학년, 연구실에서 맡고 있는 일, 관심 분야 순으로
쓴다. 사진 오른쪽을 지나 아래까지 글이 흐르므로 세 문장 이상이어야 레이아웃이
제대로 선다.
:::

::: {.student-profile}
![](images/hong-minhyeok.jpg)

**Hong Minhyeok 홍민혁** joined CWER Lab in 2026 as an undergraduate researcher.
:::

::: {.student-profile}
![](images/kim-yeowon.jpg)

**Kim Yeowon 김여원** joined CWER Lab in 2026 as an undergraduate researcher.
:::

::: {.student-profile}
![](images/kang-yun.jpg)

**Kang Yun 강윤** joined CWER Lab in 2026 as an undergraduate researcher.
:::

::: {.student-profile}
![](images/lee-suhyeon.jpg)

**Lee Suhyeon 이수현** joined CWER Lab in 2026 as an undergraduate researcher.
:::

<hr class="people-rule">

[]{.eyebrow}Alumni

*None yet.*
```


# 3. 확인

```
quarto preview
```

People 페이지에서 볼 것:

- 학생 사진 다섯 장이 모두 같은 크기로 왼쪽에 붙는가
- 둘째 사람 이름이 첫째 사람 사진 옆으로 올라붙지 않는가
- 브라우저 폭을 좁혔을 때 사진이 글 위로 떨어지는가

세 가지가 맞으면 배포한다.

```
git add .
git commit -m "Add undergraduate researchers with float profile layout"
git push
quarto publish gh-pages
```
