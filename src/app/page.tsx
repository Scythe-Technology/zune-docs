import Image from 'next/image';
import CodeExample from '../content/samples/home_code.mdx';
import { Tabs } from 'nextra/components';

export const metadata = {
  title: {
    absolute: '',
    template: 'ZUNE'
  }
};

import LOGO_DARK from '../../public/logo-dark.svg';
import LOGO_LIGHT from '../../public/logo-light.svg';
import { ParticleBackground } from './components/Particles';
import { CopyCode } from './components/Code';

export default async function Page(props) {
  return (<div className="h-screen flex justify-center overflow-visible">
    <div className="overflow-visible">
      <div className="-mt-5 flex h-[40%] items-center justify-center gap-40 overflow-visible">
        <div className="flex items-center justify-center overflow-visible">
          <div className="max-w-full shrink-0 px-4 text-center w-[120%] lg:pt-8 overflow-visible">
            <div className="mt-5 flex overflow-hidden h-80">
              <Image src={LOGO_LIGHT} className="text-center block dark:hidden mx-auto h-[140%]" width={356} height={256} alt={''} />
              <Image src={LOGO_DARK} className="text-center dark:block hidden mx-auto h-[140%]" width={356} height={256} alt={''} />
            </div>
            <h1 className="mt-6 text-lg leading-8 text-black dark:text-white">High-performance <a href="https://luau.org/">Luau</a> runtime</h1>
            <h1 className="text-lg leading-8 text-black dark:text-white">packed with features & built for developers.</h1>
            <Tabs items={['Linux/macOS/BSD', 'Windows']}>
              <Tabs.Tab>
                <div className="space-x-4 justify-center flex">
                  <div className="flex items-center justify-center text-black dark:text-neutral-200 x:ring-1 dark:ring-neutral-700 bg-white dark:bg-black font-mono text-sm py-3 px-4">
                    <div className="flex gap-1">
                      <CopyCode text="curl -sSfL https://zune.sh/install | sh" />
                    </div>
                  </div>
                </div>
                <h1 className="mt-2 text-xs"><a href="./install" target="_blank" rel="noopener noreferrer" style={{ textDecoration: "underline" }}>VIEW SOURCE</a></h1>
              </Tabs.Tab>
              <Tabs.Tab>
                <div className="space-x-4 justify-center flex">
                  <div className="flex items-center justify-center text-black dark:text-neutral-200 x:ring-1 dark:ring-neutral-700 bg-white dark:bg-black font-mono text-sm py-3 px-4">
                    <div className="flex gap-1">
                      <CopyCode text="irm https://zune.sh/install.ps1 | iex" />
                    </div>
                  </div>
                </div>
                <h1 className="mt-2 text-xs"><a href="./install.ps1" target="_blank" rel="noopener noreferrer" style={{ textDecoration: "underline" }}>VIEW SOURCE</a></h1>
              </Tabs.Tab>
            </Tabs>
            <div className="mt-5 flex items-center justify-center gap-5">
              <div className="text-white h-full">
                <a href="https://github.com/Scythe-Technology/zune" target="_blank"
                  className="inline-flex justify-center items-center rounded-md bg-black px-3.5 py-2.5 text-sm font-semibold shadow-sm hover:bg-neutral-900 focus-visible:outline focus-visible:outline-offset-2 focus-visible:outline-neutral-400"
                  rel="noreferrer" style={{ textDecoration: "none", color: "inherit" }} ><svg className="w-4 h-4 mr-2 text-gray-300 dark:text-gray-200" fill="currentColor" xmlns="http://www.w3.org/2000/svg"
                    viewBox="0 0 496 512">
                    <path
                      d="M165.9 397.4c0 2-2.3 3.6-5.2 3.6-3.3.3-5.6-1.3-5.6-3.6 0-2 2.3-3.6 5.2-3.6 3-.3 5.6 1.3 5.6 3.6zm-31.1-4.5c-.7 2 1.3 4.3 4.3 4.9 2.6 1 5.6 0 6.2-2s-1.3-4.3-4.3-5.2c-2.6-.7-5.5.3-6.2 2.3zm44.2-1.7c-2.9.7-4.9 2.6-4.6 4.9.3 2 2.9 3.3 5.9 2.6 2.9-.7 4.9-2.6 4.6-4.6-.3-1.9-3-3.2-5.9-2.9zM244.8 8C106.1 8 0 113.3 0 252c0 110.9 69.8 205.8 169.5 239.2 12.8 2.3 17.3-5.6 17.3-12.1 0-6.2-.3-40.4-.3-61.4 0 0-70 15-84.7-29.8 0 0-11.4-29.1-27.8-36.6 0 0-22.9-15.7 1.6-15.4 0 0 24.9 2 38.6 25.8 21.9 38.6 58.6 27.5 72.9 20.9 2.3-16 8.8-27.1 16-33.7-55.9-6.2-112.3-14.3-112.3-110.5 0-27.5 7.6-41.3 23.6-58.9-2.6-6.5-11.1-33.3 2.6-67.9 20.9-6.5 69 27 69 27 20-5.6 41.5-8.5 62.8-8.5s42.8 2.9 62.8 8.5c0 0 48.1-33.6 69-27 13.7 34.7 5.2 61.4 2.6 67.9 16 17.7 25.8 31.5 25.8 58.9 0 96.5-58.9 104.2-114.8 110.5 9.2 7.9 17 22.9 17 46.4 0 33.7-.3 75.4-.3 83.6 0 6.5 4.6 14.4 17.3 12.1C428.2 457.8 496 362.9 496 252 496 113.3 383.5 8 244.8 8zM97.2 352.9c-1.3 1-1 3.3.7 5.2 1.6 1.6 3.9 2.3 5.2 1 1.3-1 1-3.3-.7-5.2-1.6-1.6-3.9-2.3-5.2-1zm-10.8-8.1c-.7 1.3.3 2.9 2.3 3.9 1.6 1 3.6.7 4.3-.7.7-1.3-.3-2.9-2.3-3.9-2-.6-3.6-.3-4.3.7zm32.4 35.6c-1.6 1.3-1 4.3 1.3 6.2 2.3 2.3 5.2 2.6 6.5 1 1.3-1.3.7-4.3-1.3-6.2-2.2-2.3-5.2-2.6-6.5-1zm-11.4-14.7c-1.6 1-1.6 3.6 0 5.9 1.6 2.3 4.3 3.3 5.6 2.3 1.6-1.3 1.6-3.9 0-6.2-1.4-2.3-4-3.3-5.6-2z">
                    </path>
                  </svg>View Source</a>
              </div>
              <div className="text-white dark:text-black h-full">
                <a href="/docs/v0.6.x"
                  className="rounded-md h-full inline-block bg-black dark:bg-white px-3.5 py-2.5 text-sm font-semibold shadow-sm hover:bg-neutral-900 dark:hover:bg-neutral-400 focus-visible:outline focus-visible:outline-offset-2 focus-visible:outline-neutral-400 dark:focus-visible:outline-neutral-900"
                  rel="noreferrer" style={{ textDecoration: "none", color: "inherit" }} >Get Started</a>
              </div>
            </div>
          </div>
        </div>
        <div className="hidden align-top lg:flex content-start flex-col">
          <div className="w-[30vw] max-w-125 top-0 h-25">
            <CodeExample />
          </div>
        </div>
      </div>
    </div>
    <ParticleBackground />
    <style>{'.nx-mt-6 { margin-top: 0.25rem; } .nx-mb-4 { margin-bottom: 0rem; }'}</style>
  </div>)
}