import asyncio
import json
from playwright.async_api import async_playwright

async def test_backstage_comprehensive():
    print('🎭 VERIFICACIÓN COMPLETA DE BACKSTAGE')
    print('=' * 40)
    
    async with async_playwright() as p:
        browser = await p.chromium.launch(headless=True)
        page = await browser.new_page()
        results = {}
        
        try:
            # 1. Página principal
            print('\n1. 🔗 Conectando a Backstage...')
            response = await page.goto('http://localhost:8080', timeout=15000)
            print(f'   Status: {response.status} {"✅" if response.status == 200 else "❌"}')
            results['main_page'] = response.status == 200
            
            # 2. Título
            title = await page.title()
            print(f'   Título: {title}')
            results['title'] = title
            
            # 3. Elementos de UI
            print('\n2. 🔍 Verificando elementos UI...')
            await page.wait_for_timeout(3000)
            
            # Buscar contenido React
            content = await page.content()
            react_detected = 'react' in content.lower() or 'reactroot' in content.lower()
            print(f'   React detectado: {"✅" if react_detected else "❌"}')
            results['react'] = react_detected
            
            # Buscar Backstage
            backstage_detected = 'backstage' in content.lower()
            print(f'   Contenido Backstage: {"✅" if backstage_detected else "❌"}')
            results['backstage_content'] = backstage_detected
            
            # 4. APIs
            print('\n3. 🔍 Verificando APIs...')
            
            # Health check
            health_resp = await page.goto('http://localhost:8080/healthcheck', timeout=5000)
            health_ok = health_resp.status == 200
            print(f'   Health Check: {"✅" if health_ok else "❌"} ({health_resp.status})')
            results['health_api'] = health_ok
            
            # 5. Screenshot
            print('\n4. 📸 Generando evidencia...')
            await page.goto('http://localhost:8080', timeout=10000)
            await page.wait_for_timeout(2000)
            await page.screenshot(path='/tmp/backstage-evidence.png', full_page=True)
            print('   Screenshot: /tmp/backstage-evidence.png ✅')
            
            # 6. Score final
            checks = [v for v in results.values() if isinstance(v, bool)]
            passed = sum(checks)
            total = len(checks)
            score = (passed / total * 100) if total > 0 else 0
            
            print(f'\n🎯 RESULTADO: {score:.0f}% ({passed}/{total})')
            
            if score >= 75:
                print('🎉 BACKSTAGE FUNCIONANDO CORRECTAMENTE!')
                status = 'SUCCESS'
            else:
                print('⚠️  Algunos problemas detectados')
                status = 'PARTIAL'
                
            results['final_score'] = score
            results['status'] = status
            
            return results
            
        except Exception as e:
            print(f'❌ Error: {e}')
            return {'error': str(e), 'status': 'FAILED'}
        finally:
            await browser.close()

if __name__ == '__main__':
    result = asyncio.run(test_backstage_comprehensive())
    print(f"\nRESULTADO FINAL: {result.get('status', 'UNKNOWN')}")
