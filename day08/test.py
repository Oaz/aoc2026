
def findrank(d):
  r = d
  l = 0
  while r >= l + 1:
    l = l + 1
    r = r - l
  return (l,r)

def refindex(m,k):
  while k >= m:
    (l,r) = findrank(k - m)
    k = 2 * l - r
  return k

def pwd(seed,ps,pl):
  s = 100000000000000 + ps - 1
  a = map(lambda i: seed[refindex(len(seed), i)], range(s, s+pl))
  return ''.join(a)

print(pwd("abcde",60,8))

